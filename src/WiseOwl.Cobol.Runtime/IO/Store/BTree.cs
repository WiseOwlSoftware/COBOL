// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The B+ tree of the keyed store engine: variable-length keys and values over <see cref="PagedFile"/>'s pages, ordered by one
/// <see cref="IKeyOrder"/>. Every tree of a store is one: the prime and alternate trees of an INDEXED file, the record-number tree of a RELATIVE file, and the
/// TRANSACTIONS, UNDO and HOLDINGS trees. A store has one object for each of its trees for as long as it is open.
/// <para><b>A change is made in memory.</b> <see cref="Apply"/> copies the nodes on the path of the change (a node that has a page is never changed: a meta on the
/// medium may lead to that page) and changes the copies in place from then on; the pages they had are given up (<see cref="PagedFile.GiveUp(PagePointer)"/>). A checkpoint gives
/// every changed node a page (<see cref="Stage(Checkpoint)"/>), children before parents, so a node that a thousand statements changed is written once.</para>
/// <para><b>An edit does not fail.</b> <see cref="Prepare"/> reads what the edit of a key needs before the statement is in the log, and says how many
/// pages the edit can add; it is what can answer '30' (§2023:9.1.13.6 GR1).</para>
/// <para><b>Stamped pointers.</b> Every child reference, root and overflow link is a <see cref="PagePointer"/>; every read verifies the page against its stamp, and a
/// page that is torn, stale or misplaced throws <see cref="TornPage"/>, which the tree's reads answer as <see cref="StoreStatus.PermanentError"/>.</para>
/// <para><b>No sibling pointers.</b> A leaf's <c>next</c> is 0: a rewritten leaf's left neighbour would still name the superseded page, and re-pointing it would copy
/// every leaf to its left. A cursor crosses leaves through its root-to-leaf path instead (<see cref="BTreeCursor"/>).</para>
/// <para><b>Sizes.</b> A key is at most <see cref="MaxKeyBytes"/>; a value is inline when it is at most <see cref="MaxInlineValueBytes"/> and its whole entry fits
/// half a page body, otherwise it is an OVERFLOW chain (<see cref="OverflowChain"/>), so any two entries fit one page and a split yields two pages. A node splits when
/// it passes a page body and is merged with, or borrows from, a sibling when it falls below a quarter of one.</para>
/// <para>The page's layout is <see cref="BTreeNode"/>'s, the values and their overflow chains <see cref="ValueStore"/>'s, and a walk in key order
/// <see cref="BTreeCursor"/>'s.</para></summary>
internal sealed class BTree
{
    /// <summary>The longest key a tree holds (a longer key is refused at the OPEN with '39').</summary>
    public const int MaxKeyBytes = 1016;

    /// <summary>The longest key of a tree of the store's own: a key of a record behind a transaction's id and a content's number.</summary>
    public const int MaxStoredKeyBytes = MaxKeyBytes + sizeof(ulong) + sizeof(uint);

    /// <summary>The longest value kept inline in its leaf (a quarter of a page body); a longer one is an overflow chain.</summary>
    public const int MaxInlineValueBytes = 1016;

    /// <summary>The largest leaf entry: half a page body, so that any two entries share a page.</summary>
    public const int MaxLeafEntryBytes = PageHeader.BodyBytes / 2;

    /// <summary>A node smaller than this (a quarter of a page body) is merged with a sibling or borrows from one.</summary>
    public const int UnderflowBytes = PageHeader.BodyBytes / 4;

    /// <summary>The deepest descent a walk takes before it reads the tree as damaged (a cycle of stamped pointers).</summary>
    internal const int MaxDepth = 64;

    private readonly PagedFile _file;
    private readonly ValueStore _values;
    private BTreeChild _root;

    /// <summary>The path of the last search by a whole key, what key it was, and the version it is of: a statement asks whether a key is there, prepares its edit and makes
    /// it, and walks the tree once.</summary>
    private readonly TreePath _path = new();
    private byte[] _pathKey = new byte[64];
    private int _pathKeyBytes = -1;
    private bool _pathFound;
    private long _pathVersion = -1;

    /// <summary>The cursor handed out last. A READ NEXT seeks from the key the READ before it answered, and that is where this one stands, or beside it.</summary>
    private BTreeCursor? _lastCursor;

    /// <summary>The tree of <paramref name="file"/> in <paramref name="order"/> that starts at <paramref name="root"/> (none: empty).</summary>
    internal BTree(PagedFile file, IKeyOrder order, PagePointer root)
    {
        _file = file;
        Order = order;
        _values = new ValueStore(file);
        _root = new BTreeChild(root, null);
    }

    /// <summary>The order of the tree's keys.</summary>
    internal IKeyOrder Order { get; }

    /// <summary>The root (a cursor's walk starts here).</summary>
    internal BTreeChild ViewRoot => _root;

    /// <summary>One more at every change of the tree: a cursor that sees another one than at its last step seeks again. A checkpoint is no change: it gives nodes pages and
    /// leaves what they hold.</summary>
    internal long Version { get; private set; }

    /// <summary>The root's page as the last checkpoint left it; none for an empty tree and for one whose root changed since.</summary>
    public PagePointer Root => _root.Node?.Page ?? _root.Pointer;

    /// <summary>Whether the tree has no entry.</summary>
    public bool IsEmpty => _root.IsEmpty;

    /// <summary>Go on from <paramref name="root"/>, what a meta names: every change in memory is dropped.</summary>
    internal void Adopt(PagePointer root)
    {
        _root = new BTreeChild(root, null);
        Version++;
    }

    /// <summary>Keep no node that is on a page as it is: the next search reads its path.</summary>
    internal void DropClean()
    {
        if (_root.Node is { Dirty: false } root) _root = new BTreeChild(root.Page, null);
        _pathKeyBytes = -1;
        _lastCursor = null;
    }

    // ── Reads ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The value under <paramref name="key"/> ; <c>null</c> when there is none.</summary>
    public StoreStatus TryGet(ReadOnlySpan<byte> key, out byte[]? value) => Find(key, withKey: false, out _, out value);

    /// <summary>The value under <paramref name="key"/> and the key the entry is stored under: an order that makes two key
    /// images one (a collating sequence with equal weights) keeps the spelling the entry was inserted with, whichever
    /// spelling asked for it. Both null when there is no entry.</summary>
    public StoreStatus TryGet(ReadOnlySpan<byte> key, out byte[]? storedKey, out byte[]? value) => Find(key, withKey: true, out storedKey, out value);

    /// <summary>Whether the tree has an entry under <paramref name="key"/>.</summary>
    public StoreStatus Holds(ReadOnlySpan<byte> key, out bool found)
    {
        found = false;
        if (_root.IsEmpty) return StoreStatus.Ok;
        _file.Pages.Recycle();
        try
        {
            PathTo(key, out found);
            return StoreStatus.Ok;
        }
        catch (TornPage) { return StoreStatus.PermanentError; }
    }

    private StoreStatus Find(ReadOnlySpan<byte> key, bool withKey, out byte[]? storedKey, out byte[]? value)
    {
        storedKey = null;
        value = null;
        _file.Pages.Recycle();
        try
        {
            if (_root.IsEmpty) return StoreStatus.Ok;
            var path = PathTo(key, out bool found);
            if (!found) return StoreStatus.Ok;
            var (leaf, at, _) = path.Last;
            if (withKey) storedKey = leaf.Key(at).ToArray();
            value = _values.Read(leaf.Slot(at));
            return StoreStatus.Ok;
        }
        catch (TornPage)
        {
            return StoreStatus.PermanentError;
        }
    }

    // ── Cursors ──────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Position a cursor by <paramref name="relation"/> against <paramref name="key"/>, the whole key, or with
    /// <paramref name="prefix"/> the leading positions of each stored key (a START's partial key, §2023:14.9.41.4 GR17c) to
    /// e): the LESS relations search <i>"in reverse order"</i>, so they land on the last qualifying entry). The cursor has
    /// no current entry when none qualifies. A prefix the order does not narrow (<see cref="IKeyOrder.PrefixNarrows"/>: a
    /// partial key under a locale-based sequence) is the search GR17 c) and d) state, entry by entry, from the tree's
    /// primary-level bound and through the run that ties it (<see cref="BTreeCursor"/>'s search); a prefix as long as the key is
    /// a binary search under every order.</summary>
    public StoreStatus Seek(ReadOnlySpan<byte> key, SeekRelation relation, out BTreeCursor cursor, bool prefix = false)
    {
        _file.Pages.Recycle();
        var c = cursor = new BTreeCursor(this);
        var last = _lastCursor;
        _lastCursor = c;
        if (!prefix && last is not null && c.TryGoOnFrom(last, key, relation, out var status)) return status;
        var probe = key.ToArray();
        return c.Guard(() => c.Position(probe, relation, prefix));
    }

    /// <summary>A cursor on the first entry (none in an empty tree).</summary>
    public StoreStatus First(out BTreeCursor cursor)
    {
        _file.Pages.Recycle();
        var c = _lastCursor = cursor = new BTreeCursor(this);
        return c.Guard(c.PositionFirst);
    }

    /// <summary>A cursor on the last entry (none in an empty tree).</summary>
    public StoreStatus Last(out BTreeCursor cursor)
    {
        _file.Pages.Recycle();
        var c = _lastCursor = cursor = new BTreeCursor(this);
        return c.Guard(c.PositionLast);
    }

    // ── Changes ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Read what an edit of <paramref name="key"/> needs, the path to it and the overflow chain of the value it replaces or deletes, and answer how many pages the edit
    /// can add to those the next checkpoint writes. Throws <see cref="TornPage"/> when one of them cannot be read: nothing was changed.</summary>
    internal int Prepare(ReadOnlySpan<byte> key, int valueBytes)
    {
        int value = ValueStore.IsInline(key.Length, valueBytes) ? 0 : OverflowChain.PagesFor(valueBytes);
        if (_root.IsEmpty) return 1 + value;
        var path = PathTo(key, out bool found);
        if (found) _values.Prepare(path.Last.Node.Slot(path.Last.Index));
        // Each level: the sibling a split makes or a merge changes, and the node, unless the checkpoint writes it already; and a new root.
        int pages = path.Count + 1 + value;
        for (int level = 0; level < path.Count; level++)
            if (!path[level].Node.Dirty) pages++;
        return pages;
    }

    /// <summary>Make <paramref name="value"/> the value of <paramref name="key"/>, or take the key out (<paramref name="delete"/>; nothing happens when it is not there). The one
    /// place a tree changes: a statement and a recovery both come here with the edit as the log has it.</summary>
    internal void Apply(bool delete, ReadOnlySpan<byte> key, ReadOnlySpan<byte> value)
    {
        if (_root.IsEmpty)
        {
            if (delete) return;
            var first = NewNode(leaf: true);
            first.Marks = Order.MarksOf(key);
            first.InsertEntry(0, key, value);
            CountPending(first.Slot(0), +1);
            _root = new BTreeChild(PagePointer.None, first);
            Version++;
            return;
        }
        var path = PathTo(key, out bool found);
        if (delete && !found) return;
        var (original, at, _) = path.Last;
        // The marks are the root's; a new key raises them, and nothing lowers them (TreeMarks).
        var marks = found ? path[0].Node.Marks : path[0].Node.Marks.Max(Order.MarksOf(key));
        if (found) GiveUpValue(original.Slot(at));
        bool goesOn = !found && at > 0 && at == original.RunGoesTo;
        // An append (a new key above every key of the tree) splits off only what it added, so a sequential load
        // fills its pages (Berkeley DB's rule for a split at the right edge).
        bool append = !found && at == original.Count;
        for (int level = 0; append && level < path.Count - 1; level++) append = path[level].Index == path[level].Node.Count;
        Version++;
        var leaf = Own(original);
        if (delete) leaf.RemoveEntry(at);
        else
        {
            if (found) leaf.ReplaceValue(at, key, value);
            else leaf.InsertEntry(at, key, value);
            CountPending(leaf.Slot(at), +1);
        }
        Rebuild(path, leaf, new SplitHint(append, goesOn || append ? at : -1));
        StampRoot(marks);
    }

    /// <summary>Set or clear bit <paramref name="bit"/> of the value of <paramref name="key"/>, in its place: no entry gets longer, so no node is split. Throws <see cref="TornPage"/> when there is no
    /// such bit: the edit is of another tree than this one.</summary>
    internal void ChangeBit(ReadOnlySpan<byte> key, int bit, bool set)
    {
        if (_root.IsEmpty) throw new TornPage(PageCheck.ChecksumFails);
        var path = PathTo(key, out bool found);
        var (original, at, _) = path.Last;
        if (!found) throw new TornPage(PageCheck.ChecksumFails);
        var marks = path[0].Node.Marks;
        var leaf = Own(original);
        if (!leaf.TryChangeBit(at, bit, set)) throw new TornPage(PageCheck.ChecksumFails);
        Version++;
        if (ReferenceEquals(leaf, original)) return;   // changed before, and every node above it
        Rebuild(path, leaf, new SplitHint(false, -1));
        StampRoot(marks);
    }

    /// <summary>How a node that got too large is split: at the right edge of the tree (<paramref name="AtEdge"/>), or behind the entry <paramref name="Behind"/> of the leaf, where
    /// a run of rising keys goes on (-1: in the middle).</summary>
    private readonly record struct SplitHint(bool AtEdge, int Behind);

    /// <inheritdoc cref="PageCache.Recycle"/>
    internal void Recycle() => _file.Pages.Recycle();

    /// <inheritdoc cref="PageIo.CountSearches"/>
    internal void CountSearches(int nodes) => _file.Pages.CountSearches(nodes);

    private void CountPending(BTreeSlot slot, int sign)
    {
        if (slot.Pending is { } value) _file.CountDirty(sign * OverflowChain.PagesFor(value.Length));
    }

    private void GiveUpValue(BTreeSlot slot)
    {
        if (slot.Pending is not null) CountPending(slot, -1);
        else if (!slot.IsInline) _values.GiveUp(slot);
    }

    private BTreeNode NewNode(bool leaf)
    {
        _file.CountDirty(1);
        return new BTreeNode(leaf, _file.Pages.Arrays);
    }

    // ── The edit's shape: copy the path, fix every level, set the root ──────────────────────────────────────────

    /// <summary>The path to <paramref name="key"/>: every internal node with the child taken, then the leaf with the
    /// key's position (its lower bound) and whether it is there. It is good until the next search by a key or the next change.</summary>
    private TreePath PathTo(ReadOnlySpan<byte> key, out bool found)
    {
        if (_pathVersion == Version && !_path.HasGone && key.Length == _pathKeyBytes && key.SequenceEqual(_pathKey.AsSpan(0, _pathKeyBytes)))
        {
            found = _pathFound;
            return _path;
        }
        _pathVersion = -1;
        _path.Clear();
        var probe = new KeySearch.KeyProbe(Order, key, prefix: false);   // one probe for every level of the descent
        if (_root.Node is not { } node)
        {
            _root = _root with { Node = node = Load(_root) };   // the root stays: every walk starts there
            node.Hold();
        }
        while (!node.IsLeaf)
        {
            int child = KeySearch.Bound(node, probe, orEqual: true);
            _path.Add(node, child);
            node = Load(node.Child(child));
        }
        int at = KeySearch.Bound(node, probe, orEqual: false);
        found = at < node.Count && probe.Against(node.Key(at)) == 0;
        _path.Add(node, at);
        CountSearches(_path.Count);
        if (key.Length > _pathKey.Length) _pathKey = new byte[Math.Max(key.Length, 2 * _pathKey.Length)];
        key.CopyTo(_pathKey);
        (_pathKeyBytes, _pathFound, _pathVersion) = (key.Length, found, Version);
        return _path;
    }

    /// <summary>The node <paramref name="node"/> as the edit may change it: itself when it has no page,
    /// otherwise a copy, its page given up.</summary>
    private BTreeNode Own(BTreeNode node)
    {
        if (node.Dirty) return node;
        _file.GiveUp(node.Page);
        _file.CountDirty(1);
        return node.Clone(_file.Pages.Arrays);
    }

    /// <summary>The node <paramref name="node"/>, whose entries the edit moves into another: only read, and gone.</summary>
    private BTreeNode Taken(BTreeNode node)
    {
        if (node.Dirty) _file.CountDirty(-1);
        else _file.GiveUp(node.Page);
        return node;
    }

    /// <summary>Re-link the changed <paramref name="leaf"/> up <paramref name="path"/>: each ancestor copied, a node past
    /// a page body split into its parent, a node that SHRANK below a quarter of one (or emptied) rebalanced with a
    /// sibling, and the root set. The path holds each node's size before the change (<see cref="TreeStep.Bytes"/>): a node that
    /// grew is never rebalanced, so an append's small right page is left to fill.</summary>
    private void Rebuild(TreePath path, BTreeNode leaf, SplitHint hint)
    {
        var child = leaf;
        for (int level = path.Count - 2; level >= 0; level--)
        {
            var (original, index, _) = path[level];
            var parent = Own(original);
            parent.SetChild(index, new BTreeChild(PagePointer.None, child));
            FixChild(parent, index, path[level + 1].Bytes, hint);
            child = parent;
        }
        SetRoot(child, hint);
    }

    private void FixChild(BTreeNode parent, int index, int sizeBefore, SplitHint hint)
    {
        var child = parent.Child(index).Node!;
        int size = child.Bytes;
        if (size > PageHeader.BodyBytes)
        {
            var right = Split(child, hint, out var separator);
            parent.InsertSeparator(index, separator, right);
        }
        else if (parent.Count > 0 && (child.Count == 0 || (size < sizeBefore && size < UnderflowBytes)))
            Rebalance(parent, index);
    }

    /// <summary>Merge the child at <paramref name="index"/> with a sibling when both fit one page, otherwise share their
    /// entries between two (a borrow); the parent's separator follows. A sibling that cannot be read is left
    /// alone, and so is the small child: a node may be small, or have no entry at all.</summary>
    private void Rebalance(BTreeNode parent, int index)
    {
        int l = index < parent.Count ? index : index - 1;
        BTreeNode left, right;
        try { (left, right) = (Load(parent.Child(l)), Load(parent.Child(l + 1))); }
        catch (TornPage) { return; }
        left = Own(left);
        right = Taken(right);
        left.Absorb(parent.Key(l), right);
        parent.SetChild(l, new BTreeChild(PagePointer.None, left));
        if (left.Bytes <= PageHeader.BodyBytes)
        {
            parent.RemoveSeparator(l);
            return;
        }
        var newRight = Split(left, new SplitHint(false, -1), out var separator);
        parent.ReplaceSeparator(l, separator, newRight);
    }

    /// <summary>Split <paramref name="node"/>, which keeps the left part: where the larger half is smallest, or where a run of rising keys goes on
    /// (<paramref name="hint"/>). In a leaf that is behind the run's last entry, or before it when that is the leaf's last: the pages the run leaves behind are full. An internal
    /// node at the tree's right edge gives up its last key with its two children. A leaf's separator is the right part's first key; an internal
    /// node promotes the key between the parts.</summary>
    private BTreeNode Split(BTreeNode node, SplitHint hint, out byte[] separator)
    {
        _file.CountDirty(1);
        int n = node.Count;
        if (node.IsLeaf)
        {
            int total = node.Bytes, left = 0, best = 1, bestMax = int.MaxValue;
            int behindRun = hint.Behind < 0 ? 0 : hint.Behind == n - 1 ? n - 1 : hint.Behind + 1;
            for (int m = 1; m < n; m++)
            {
                left += node.EntryBytes(m - 1);
                int larger = Math.Max(left, total - left);
                if (m == behindRun && larger <= PageHeader.BodyBytes)
                {
                    best = m;
                    break;
                }
                if (larger < bestMax) (best, bestMax) = (m, larger);
            }
            return node.SplitAfter(best, out separator);
        }
        int all = node.Bytes - PagePointer.Bytes, before = 0, mid = 1, midMax = int.MaxValue;
        for (int m = 1; m < n - 1; m++)
        {
            before += node.EntryBytes(m - 1);
            int after = all - before - node.EntryBytes(m);
            int larger = Math.Max(before, after);
            if (larger < midMax) (mid, midMax) = (m, larger);
        }
        if (hint.AtEdge && n >= 3) mid = n - 2;
        return node.SplitAfter(mid, out separator);
    }

    /// <summary>Make <paramref name="top"/> the root: a new root above it when it split, its only child when it is an
    /// internal node left without a key, and an empty tree when it is a leaf left without an entry.</summary>
    private void SetRoot(BTreeNode top, SplitHint hint)
    {
        while (true)
        {
            if (top.Bytes > PageHeader.BodyBytes)
            {
                var right = Split(top, hint, out var separator);
                top.Marks = default;                                  // top is not the root (StampRoot marks the new one)
                var root = NewNode(leaf: false);
                root.SetChild(0, new BTreeChild(PagePointer.None, top));
                root.InsertSeparator(0, separator, right);
                top = root;
                continue;
            }
            if (!top.IsLeaf && top.Count == 0)
            {
                var only = top.Child(0);
                _file.CountDirty(-1);
                if (only.Node is { Dirty: true } changed)
                {
                    top = changed;
                    continue;
                }
                _root = only;
                return;
            }
            _root = new BTreeChild(PagePointer.None, top);
            if (!top.IsLeaf || top.Count > 0) return;
            _root = default;
            _file.CountDirty(-1);
            return;
        }
    }

    /// <summary>Put <paramref name="marks"/> on the root the edit left: the root is a node the edit changed, except when
    /// a collapse made an untouched child the root, a page written as a child, so its marks are zeros, and it is copied
    /// to carry the tree's when they are not. An emptied tree keeps none: no key is left for them to bound.</summary>
    private void StampRoot(TreeMarks marks)
    {
        if (_root.IsEmpty) return;
        if (_root.Node is not { Dirty: true } root)
        {
            if (marks == default) return;
            root = Own(Load(_root));
            _root = new BTreeChild(PagePointer.None, root);
        }
        root.Marks = marks;
    }

    // ── Loading nodes ─────────────────────────────────────────────────────────────────────

    /// <summary>The node <paramref name="c"/> references: in memory, or read from its page.</summary>
    internal BTreeNode Load(BTreeChild c) => c.Node ?? Fetch(_file, c.Pointer);

    /// <summary>The value of a leaf's <paramref name="slot"/>, its overflow chain read and verified when it has one.</summary>
    internal byte[] ValueOf(BTreeSlot slot) => _values.Read(slot);

    /// <summary>The node on the page <paramref name="pointer"/> stamps, read through it: decoded once and
    /// then served by the page cache (<see cref="PagedFile.ReadNode"/>); a page that does not verify, or does
    /// not hold a node, throws <see cref="TornPage"/>. The node carries its page and is never changed.</summary>
    private static BTreeNode Fetch(PagedFile file, PagePointer pointer)
    {
        var check = file.ReadNode(pointer, out var node);
        if (check != PageCheck.Whole) throw new TornPage(check);
        return node ?? throw new TornPage(PageCheck.ChecksumFails);
    }

    // ── A checkpoint ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Hand every changed node and every value that waits for its chain to <paramref name="checkpoint"/>, children before parents; the root's page, as it will be
    /// when the checkpoint is made. The nodes stay as they are until then (<see cref="BTreeNode.Settle"/>).</summary>
    internal PagePointer Stage(Checkpoint checkpoint)
    {
        _root.Node?.Hold();   // it is on a page from now on, and stays
        return _root.IsEmpty ? PagePointer.None : Stage(_root, checkpoint);
    }

    private static PagePointer Stage(BTreeChild c, Checkpoint checkpoint)
    {
        if (c.Node is not { Dirty: true } node) return c.Node?.Page ?? c.Pointer;
        if (node.IsLeaf) ValueStore.Stage(node, checkpoint);
        else
            for (int i = 0; node.HasNodes && i < node.ChildCount; i++)
                if (node.Child(i) is { Node.Dirty: true } changed) node.SetPointer(i, Stage(changed, checkpoint));
        return checkpoint.Add(node);
    }

    /// <summary>Hand every page the tree is on to <paramref name="visit"/>, overflow pages included. Throws <see cref="TornPage"/> at one that does not verify.</summary>
    internal void Reach(Action<PagePointer> visit)
    {
        if (!_root.IsEmpty) Reach(_root, visit, 0);
    }

    private void Reach(BTreeChild c, Action<PagePointer> visit, int depth)
    {
        if (depth > MaxDepth) throw new TornPage(PageCheck.ChecksumFails);
        var node = Load(c);
        if (!node.Dirty) visit(node.Page);
        if (!node.IsLeaf)
        {
            for (int i = 0; i < node.ChildCount; i++) Reach(node.Child(i), visit, depth + 1);
            return;
        }
        for (int i = 0; i < node.Count; i++)
            if (node.Slot(i) is { IsInline: false, Pending: null } slot) _values.Reach(slot, visit);
    }
}
