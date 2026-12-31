// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The B+ tree of the keyed store engine:
/// variable-length keys and values over <see cref="PagedFile"/>'s pages, ordered by one
/// <see cref="IKeyOrder"/>. Every tree of the format is an instance: the prime and alternate trees of an INDEXED file,
/// the record-number tree of a RELATIVE file, the FREE tree and the ledger tree, and the TRANSACTIONS,
/// UNDO and HOLDINGS trees.
/// <para><b>Path copying, one write per page per statement.</b> A change never touches a page: it copies
/// the nodes on its path in memory (the edit), and <see cref="Flush"/> writes each changed node once, children before
/// parents, to pages of the statement's reservation, then hands the statement every page the tree stopped referencing.
/// So no page either slot references is ever written, and no (page, generation) pair is written twice however many
/// changes a statement makes to one tree. Because every change is in memory until the flush, the pages a statement will
/// write (<see cref="PagesToWrite"/>) are known before it begins, and its reservation is sized exactly.</para>
/// <para><b>Stamped pointers.</b> Every child reference, root and overflow link is a <see cref="PagePointer"/>; every
/// read verifies the page against its stamp, and a page that is torn, stale or misplaced answers '30' (§2023:9.1.13.6 GR1)
/// through <see cref="StoreStatus.PermanentError"/>. A failed read or write discards the pending edit: the tree is then as
/// its last flush left it.</para>
/// <para><b>No sibling pointers.</b> A leaf's <c>next</c> is 0: a rewritten leaf's left neighbour would still name the
/// superseded page, and re-pointing it would copy every leaf to its left (a referenced page is never rewritten in place). A cursor crosses
/// leaves through its root-to-leaf path instead (<see cref="BTreeCursor"/>).</para>
/// <para><b>Sizes.</b> A key is at most <see cref="MaxKeyBytes"/>; a value is inline when it is at most
/// <see cref="MaxInlineValueBytes"/> and its whole entry fits half a page body, otherwise it is an OVERFLOW chain
/// (<see cref="OverflowChain"/>), so any two entries fit one page and a split yields two pages. A node splits when
/// it passes a page body and is merged with, or borrows from, a sibling when it falls below a quarter of one.</para>
/// <para><b>Two arrangements, one engine.</b> This type is the edit engine both share; what differs is whether
/// a flushed node stays in memory (<see cref="KeepsNodes"/>). A <see cref="PagedTree"/> reads the nodes a walk needs and keeps
/// none past a flush; a <see cref="ResidentTree"/> holds every node in memory: the ledger, read whole at every adoption
/// anyway. The page's layout is <see cref="BTreeNode"/>'s, the values and their overflow chains <see cref="ValueStore"/>, and
/// a walk in key order <see cref="BTreeCursor"/>.</para></summary>
internal abstract class BTree
{
    /// <summary>The longest key a tree holds (a longer key is refused at the OPEN with '39').</summary>
    public const int MaxKeyBytes = 1016;

    /// <summary>The longest value kept inline in its leaf (a quarter of a page body); a longer one is an overflow chain.</summary>
    public const int MaxInlineValueBytes = 1016;

    /// <summary>The largest leaf entry: half a page body, so that any two entries share a page.</summary>
    public const int MaxLeafEntryBytes = PageHeader.BodyBytes / 2;

    /// <summary>A node smaller than this (a quarter of a page body) is merged with a sibling or borrows from one.</summary>
    public const int UnderflowBytes = PageHeader.BodyBytes / 4;

    /// <summary>The deepest descent a walk takes before it reads the tree as damaged (a cycle of stamped pointers).</summary>
    internal const int MaxDepth = 64;

    private readonly PagedFile _file;
    private readonly IKeyOrder _order;
    private readonly ValueStore _values;
    private readonly List<PagePointer> _superseded = [];
    private BTreeChild _root;
    private BTreeChild _flushed;

    /// <inheritdoc cref="Version"/>
    private long _version;

    /// <summary>A tree over <paramref name="file"/> in <paramref name="order"/> whose root, as its last flush left it, is
    /// <paramref name="root"/> (the default: empty).</summary>
    private protected BTree(PagedFile file, IKeyOrder order, BTreeChild root)
    {
        _file = file;
        _order = order;
        _values = new ValueStore(file);
        _root = _flushed = root;
    }

    /// <summary>The one difference of the two arrangements: whether the tree keeps a node the flush wrote in memory beside its page
    /// (<see cref="ResidentTree"/>), or the page alone (<see cref="PagedTree"/>).</summary>
    private protected abstract bool KeepsNodes { get; }

    private BTreeChild Retained(BTreeChild flushed) => KeepsNodes ? flushed : flushed with { Node = null };

    /// <summary>The file the tree's pages are read from.</summary>
    private protected PagedFile File => _file;

    /// <summary>The order of the tree's keys.</summary>
    internal IKeyOrder Order => _order;

    /// <summary>The root of the pending edit's view (the cursor's walk starts here).</summary>
    internal BTreeChild ViewRoot => _root;

    /// <summary>The root as the last flush left it.</summary>
    private protected BTreeChild FlushedRoot => _flushed;

    /// <summary>One more at every change of the tree's view: an edit, a flush, a discard, an adoption. A cursor compares
    /// it, never the root: an edit to a node this edit already copied changes that node in place and leaves the root the
    /// same.</summary>
    internal long Version => _version;

    /// <summary>Take <paramref name="root"/> as the root the last flush left, dropping nothing pending (the caller checked):
    /// the view changes, so every cursor re-seeks at its next step.</summary>
    private protected void Rebase(BTreeChild root)
    {
        _root = _flushed = root;
        _version++;
    }

    /// <summary>The root as the last flush left it.</summary>
    public PagePointer Root => _flushed.Pointer;

    /// <summary>Whether an edit is pending.</summary>
    public bool HasPendingChanges => _root != _flushed;

    /// <summary>The pages the pending edit stopped referencing, in the order it stopped (tree pages and overflow pages).</summary>
    public IReadOnlyList<PagePointer> Superseded => _superseded;

    /// <summary>Whether a shrunken node is merged with or borrows from a sibling. The ledger's own bookkeeping turns it off
    /// while it settles the pages it writes itself (<see cref="Ledger"/>), so its page count only grows.</summary>
    internal bool Rebalancing { get; set; } = true;

    /// <summary>The pages <see cref="Flush"/> will write: every changed node and the overflow chains of new values.</summary>
    public int PagesToWrite => Count(_root);

    /// <summary>The tree's high-water marks (<see cref="TreeMarks"/>; the pending edit's view): its root's, zeros for an
    /// empty tree. Reading them reads the root.</summary>
    internal StoreStatus ReadMarks(out TreeMarks marks)
    {
        marks = default;
        try
        {
            if (!_root.IsEmpty) marks = Load(_root).Marks;
            return StoreStatus.Ok;
        }
        catch (TornPage)
        {
            return StoreStatus.PermanentError;
        }
    }

    // ── Reads ───────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The value under <paramref name="key"/> (the pending edit's view); <c>null</c> when there is none.</summary>
    public StoreStatus TryGet(ReadOnlySpan<byte> key, out byte[]? value) => Find(key, withKey: false, out _, out value);

    /// <summary>The value under <paramref name="key"/> and the key the entry is stored under: an order that makes two key
    /// images one (a collating sequence with equal weights) keeps the spelling the entry was inserted with, whichever
    /// spelling asked for it. Both null when there is no entry.</summary>
    public StoreStatus TryGet(ReadOnlySpan<byte> key, out byte[]? storedKey, out byte[]? value) => Find(key, withKey: true, out storedKey, out value);

    private StoreStatus Find(ReadOnlySpan<byte> key, bool withKey, out byte[]? storedKey, out byte[]? value)
    {
        storedKey = null;
        value = null;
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
        var c = cursor = new BTreeCursor(this);
        var probe = key.ToArray();
        return c.Guard(() => c.Position(probe, relation, prefix));
    }

    /// <summary>A cursor on the first entry (none in an empty tree).</summary>
    public StoreStatus First(out BTreeCursor cursor)
    {
        var c = cursor = new BTreeCursor(this);
        return c.Guard(c.PositionFirst);
    }

    /// <summary>A cursor on the last entry (none in an empty tree).</summary>
    public StoreStatus Last(out BTreeCursor cursor)
    {
        var c = cursor = new BTreeCursor(this);
        return c.Guard(c.PositionLast);
    }

    // ── Changes (in memory until Flush) ─────────────────────────────────────────────────────────────────────────

    private enum ChangeKind { Insert, Put, Replace, Delete }

    /// <summary>Insert <paramref name="key"/> → <paramref name="value"/> when the key is absent
    /// (<paramref name="inserted"/> false when it is present: nothing changes).</summary>
    public StoreStatus Insert(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value, out bool inserted) =>
        Change(key, value, ChangeKind.Insert, out inserted);

    /// <summary>Insert or replace <paramref name="key"/> → <paramref name="value"/>.</summary>
    public StoreStatus Put(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value) => Put(key, value, out _);

    /// <summary><see cref="Put(ReadOnlySpan{byte}, ReadOnlySpan{byte})"/>, saying in <paramref name="isNew"/> whether the key was absent.</summary>
    private protected StoreStatus Put(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value, out bool isNew) =>
        Change(key, value, ChangeKind.Put, out _, out isNew);

    /// <summary>Replace the value of a present <paramref name="key"/> (<paramref name="replaced"/> false when absent).</summary>
    public StoreStatus Replace(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value, out bool replaced) =>
        Change(key, value, ChangeKind.Replace, out replaced);

    /// <summary>Delete <paramref name="key"/> (<paramref name="deleted"/> false when absent).</summary>
    public StoreStatus Delete(ReadOnlySpan<byte> key, out bool deleted) => Change(key, [], ChangeKind.Delete, out deleted);

    private StoreStatus Change(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value, ChangeKind kind, out bool done) =>
        Change(key, value, kind, out done, out _);

    private StoreStatus Change(ReadOnlySpan<byte> key, ReadOnlySpan<byte> value, ChangeKind kind, out bool done, out bool isNew)
    {
        done = isNew = false;
        if (key.Length > MaxKeyBytes)
            throw new ArgumentException($"a key holds at most {MaxKeyBytes} bytes, not {key.Length}; the OPEN refuses the declaration first", nameof(key));
        try
        {
            if (_root.IsEmpty)
            {
                if (kind is ChangeKind.Replace or ChangeKind.Delete) return StoreStatus.Ok;
                var first = new BTreeNode(leaf: true) { Marks = _order.MarksOf(key) };
                first.InsertEntry(0, key, value);
                _root = new BTreeChild(PagePointer.None, first);
                _version++;
                done = isNew = true;
                return StoreStatus.Ok;
            }
            var path = PathTo(key, out bool found);
            if (found ? kind == ChangeKind.Insert : kind is ChangeKind.Replace or ChangeKind.Delete) return StoreStatus.Ok;
            var (original, at, _) = path.Last;
            // The marks are the root's; a new key raises them, and nothing lowers them (TreeMarks).
            var marks = found || kind == ChangeKind.Delete ? path[0].Node.Marks : path[0].Node.Marks.Max(_order.MarksOf(key));
            if (found) _values.Supersede(original.Slot(at), _superseded);
            // An append (a new key above every key of the tree) splits off only what it added, so a sequential load
            // fills its pages (Berkeley DB's rule for a split at the right edge).
            bool append = !found && at == original.Count;
            for (int level = 0; append && level < path.Count - 1; level++) append = path[level].Index == path[level].Node.Count;
            _version++;
            var leaf = Own(original);
            if (kind == ChangeKind.Delete) leaf.RemoveEntry(at);
            else if (found) leaf.ReplaceValue(at, key, value);
            else leaf.InsertEntry(at, key, value);
            Rebuild(path, leaf, append);
            StampRoot(marks);
            done = true;
            isNew = !found;
            return StoreStatus.Ok;
        }
        catch (TornPage)
        {
            Discard();
            done = isNew = false;
            return StoreStatus.PermanentError;
        }
    }

    /// <summary>Delete every entry at once, as for a transaction's UNDO tree, which its COMMIT, ROLLBACK or a dead owner's
    /// rollback retires whole:
    /// every page the tree references, its nodes and its values' overflow chains, read to be found,
    /// is superseded, so the statement that flushes the edit releases them all, and the tree is empty. A torn page
    /// answers '30' and discards the edit.</summary>
    public StoreStatus Clear()
    {
        try
        {
            if (_root.IsEmpty) return StoreStatus.Ok;
            SupersedeAll(_root, 0);
            _root = default;
            _version++;
            return StoreStatus.Ok;
        }
        catch (TornPage)
        {
            Discard();
            return StoreStatus.PermanentError;
        }
    }

    private void SupersedeAll(BTreeChild c, int depth)
    {
        if (depth > MaxDepth) throw new TornPage(PageCheck.ChecksumFails);
        var node = Load(c);
        if (!c.Pointer.IsNone) _superseded.Add(c.Pointer);
        if (node.IsLeaf)
            for (int i = 0; i < node.Count; i++) _values.Supersede(node.Slot(i), _superseded);
        else
            for (int i = 0; i < node.ChildCount; i++) SupersedeAll(node.Child(i), depth + 1);
    }

    /// <summary>Write the pending edit through <paramref name="sink"/> (overflow chains, then each changed node once,
    /// children before parents) and release every page it superseded; the new root. A refused write discards the edit
    /// and answers '30' (the statement is refused; nothing it wrote is reachable).</summary>
    public StoreStatus Flush(IPageSink sink, out PagePointer root)
    {
        if (!HasPendingChanges)
        {
            root = _root.Pointer;
            return StoreStatus.Ok;
        }
        bool refused = false;
        var written = _root.IsEmpty ? default : FlushChild(_root, sink, ref refused);
        if (refused)
        {
            Discard();
            root = PagePointer.None;
            return StoreStatus.PermanentError;
        }
        foreach (var page in _superseded) sink.Release(page);
        _superseded.Clear();
        _root = _flushed = Retained(written);
        _version++;
        root = written.Pointer;
        return StoreStatus.Ok;
    }

    /// <summary>Drop the pending edit: the tree is as its last flush left it.</summary>
    public void Discard()
    {
        _root = _flushed;
        _superseded.Clear();
        _version++;
    }

    // ── The edit's shape: copy the path, fix every level, set the root ──────────────────────────────────────────

    /// <summary>The path to <paramref name="key"/>: every internal node with the child taken, then the leaf with the
    /// key's position (its lower bound) and whether it is there.</summary>
    private TreePath PathTo(ReadOnlySpan<byte> key, out bool found)
    {
        var path = new TreePath();
        var probe = new KeySearch.KeyProbe(_order, key, prefix: false);   // one probe for every level of the descent
        var node = Load(_root);
        while (!node.IsLeaf)
        {
            int child = KeySearch.Bound(node, probe, orEqual: true);
            path.Add(node, child);
            node = Load(node.Child(child));
        }
        int at = KeySearch.Bound(node, probe, orEqual: false);
        found = at < node.Count && probe.Against(node.Key(at)) == 0;
        path.Add(node, at);
        return path;
    }

    /// <summary>The node <paramref name="node"/> as this edit may change it: itself when this edit already copied it,
    /// otherwise a copy, its page superseded.</summary>
    private BTreeNode Own(BTreeNode node)
    {
        if (node.Dirty) return node;
        _superseded.Add(node.Page);
        return node.Clone();
    }

    /// <summary>The node <paramref name="node"/>, whose entries the edit moves into another: only read, and its page superseded.</summary>
    private BTreeNode Taken(BTreeNode node)
    {
        if (!node.Dirty) _superseded.Add(node.Page);
        return node;
    }

    /// <summary>Re-link the changed <paramref name="leaf"/> up <paramref name="path"/>: each ancestor copied, a node past
    /// a page body split into its parent, a node that SHRANK below a quarter of one (or emptied) rebalanced with a
    /// sibling, and the root set. The path holds each node's size before the change (<see cref="TreeStep.Bytes"/>): a node that
    /// grew is never rebalanced, so an append's small right page is left to fill.</summary>
    private void Rebuild(TreePath path, BTreeNode leaf, bool append)
    {
        var child = leaf;
        for (int level = path.Count - 2; level >= 0; level--)
        {
            var (original, index, _) = path[level];
            var parent = Own(original);
            parent.SetChild(index, new BTreeChild(PagePointer.None, child));
            FixChild(parent, index, path[level + 1].Bytes, append);
            child = parent;
        }
        SetRoot(child, append);
    }

    private void FixChild(BTreeNode parent, int index, int sizeBefore, bool append)
    {
        var child = parent.Child(index).Node!;
        int size = child.Bytes;
        if (size > PageHeader.BodyBytes)
        {
            var right = Split(child, append, out var separator);
            parent.InsertSeparator(index, separator, right);
        }
        else if (Rebalancing && parent.Count > 0 && (child.Count == 0 || (size < sizeBefore && size < UnderflowBytes)))
            Rebalance(parent, index);
    }

    /// <summary>Merge the child at <paramref name="index"/> with a sibling when both fit one page, otherwise share their
    /// entries between two (a borrow); the parent's separator follows.</summary>
    private void Rebalance(BTreeNode parent, int index)
    {
        int l = index < parent.Count ? index : index - 1;
        var left = Own(Load(parent.Child(l)));
        var right = Taken(Load(parent.Child(l + 1)));
        left.Absorb(parent.Key(l), right);
        parent.SetChild(l, new BTreeChild(PagePointer.None, left));
        if (left.Bytes <= PageHeader.BodyBytes)
        {
            parent.RemoveSeparator(l);
            return;
        }
        var newRight = Split(left, append: false, out var separator);
        parent.ReplaceSeparator(l, separator, newRight);
    }

    /// <summary>Split <paramref name="node"/>, which keeps the left part: where the larger half is smallest, or (for an
    /// <paramref name="append"/> at the right edge) just past what fitted before the append (a leaf's last entry, an
    /// internal node's last key with its two children). A leaf's separator is the right part's first key; an internal
    /// node promotes the key between the parts.</summary>
    private static BTreeNode Split(BTreeNode node, bool append, out byte[] separator)
    {
        int n = node.Count;
        if (node.IsLeaf)
        {
            int total = node.Bytes, left = 0, best = 1, bestMax = int.MaxValue;
            for (int m = 1; m < n; m++)
            {
                left += node.EntryBytes(m - 1);
                int larger = Math.Max(left, total - left);
                if (larger < bestMax) (best, bestMax) = (m, larger);
            }
            if (append && total - node.EntryBytes(n - 1) <= PageHeader.BodyBytes) best = n - 1;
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
        if (append && n >= 3) mid = n - 2;
        return node.SplitAfter(mid, out separator);
    }

    /// <summary>Make <paramref name="top"/> the root: a new root above it when it split, its only child when it is an
    /// internal node left without a key, and an empty tree when it is a leaf left without an entry (kept as an empty
    /// leaf while rebalancing is off, so the page count of the ledger's settling only grows).</summary>
    private void SetRoot(BTreeNode top, bool append)
    {
        while (true)
        {
            if (top.Bytes > PageHeader.BodyBytes)
            {
                var right = Split(top, append, out var separator);
                top.Marks = default;                                  // top is not the root (StampRoot marks the new one)
                var root = new BTreeNode(leaf: false);
                root.SetChild(0, new BTreeChild(PagePointer.None, top));
                root.InsertSeparator(0, separator, right);
                top = root;
                continue;
            }
            if (!top.IsLeaf && top.Count == 0)
            {
                var only = top.Child(0);
                if (only.Node is { Dirty: true } changed)
                {
                    top = changed;
                    continue;
                }
                _root = only;
                return;
            }
            _root = top.IsLeaf && top.Count == 0 && Rebalancing ? default : new BTreeChild(PagePointer.None, top);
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

    // ── Loading, writing and counting nodes ─────────────────────────────────────────────────────────────────────

    /// <summary>The node <paramref name="c"/> references: in memory, or read from its page.</summary>
    internal BTreeNode Load(BTreeChild c) => c.Node ?? Fetch(_file, c.Pointer);

    /// <summary>The value of a leaf's <paramref name="slot"/>, its overflow chain read and verified when it has one.</summary>
    internal byte[] ValueOf(BTreeSlot slot) => _values.Read(slot);

    /// <summary>The node on the page <paramref name="pointer"/> stamps, read through it: decoded once and
    /// then served by the page cache (<see cref="PagedFile.ReadNode"/>); a page that does not verify, or does
    /// not hold a node, throws <see cref="TornPage"/>. The node carries its page and is never changed.</summary>
    private protected static BTreeNode Fetch(PagedFile file, PagePointer pointer)
    {
        var check = file.ReadNode(pointer, out var node);
        if (check != PageCheck.Whole) throw new TornPage(check);
        return node ?? throw new TornPage(PageCheck.ChecksumFails);
    }

    private BTreeChild FlushChild(BTreeChild c, IPageSink sink, ref bool refused)
    {
        if (c.Node is not { Dirty: true } node) return c;
        if (node.IsLeaf) ValueStore.WritePending(node, sink, ref refused);
        else if (node.HasNodes)
        {
            for (int i = 0; i < node.ChildCount && !refused; i++)
                if (node.Child(i) is { Node.Dirty: true } changed) node.SetChild(i, FlushChild(changed, sink, ref refused));
            if (!KeepsNodes) node.ForgetChildren();
        }
        var page = refused ? PagePointer.None
            : sink.Write(node.IsLeaf ? PageKind.Leaf : PageKind.Internal, node.PageToWrite(), 0, (ushort)node.Count, 0, node.Marks);
        refused |= page.IsNone;
        node.Page = page;
        return Retained(new BTreeChild(page, node));
    }

    private static int Count(BTreeChild c)
    {
        if (c.Node is not { Dirty: true } node) return 0;
        if (node.IsLeaf) return 1 + ValueStore.PagesToWrite(node);
        int pages = 1;
        for (int i = 0; node.HasNodes && i < node.ChildCount; i++) pages += Count(node.Child(i));
        return pages;
    }
}
