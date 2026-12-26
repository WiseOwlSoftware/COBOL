// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>A cursor over the tree (READ NEXT and READ PREVIOUS are cursor steps): the root-to-leaf path
/// of its current entry. A step within a leaf reads nothing; a step across leaves climbs the path to the first
/// ancestor with a further child and descends from there, reading only the pages it descends through (the tree has
/// no sibling pointers, <see cref="BTree"/>). A cursor whose tree changed since it was positioned (an edit, a flush,
/// a discard, an adoption, the tree's change counter moved, whether or not its root did) re-seeks from its current
/// key, strictly above it for <see cref="Next"/>, strictly below for <see cref="Previous"/>, so a step never walks
/// a superseded path, nor a node an edit changed in place under it.</summary>
internal sealed class BTreeCursor
{
    private readonly BTree _tree;
    private readonly List<(BTreeNode Node, int Index)> _path = [];
    private long _positionedAt;

    internal BTreeCursor(BTree tree) => _tree = tree;

    /// <summary>Whether the cursor is on an entry.</summary>
    public bool HasCurrent { get; private set; }

    /// <summary>The current entry's key as its leaf holds it (empty with no current entry).</summary>
    private byte[] _key = [];

    /// <summary>The current entry's key in an array of the caller's own (empty with no current entry).</summary>
    public byte[] Key => [.. _key];

    /// <summary>The current entry's value, its overflow chain read and verified when it has one. When the tree changed
    /// since the cursor was positioned the value is looked up by the current key (the path's nodes may have changed
    /// in place); a current entry the change deleted is the caller's defect and is refused loudly.</summary>
    public StoreStatus ReadValue(out byte[] value)
    {
        if (!HasCurrent) throw new InvalidOperationException("the cursor has no current entry");
        if (_tree.Version != _positionedAt)
        {
            var looked = _tree.TryGet(_key, out var current);
            if (looked == StoreStatus.Ok && current is null)
                throw new InvalidOperationException("the cursor's current entry was deleted after it was positioned");
            value = current ?? [];
            return looked;
        }
        byte[] read = [];
        var status = Guard(() =>
        {
            var (leaf, at) = _path[^1];
            read = _tree.ValueOf(leaf.Slots[at]);
        }, keepPosition: true);
        value = read;
        return status;
    }

    /// <summary>Step to the next entry in key order (none past the last).</summary>
    public StoreStatus Next() => Step(forward: true);

    /// <summary>Step to the previous entry in key order (none before the first).</summary>
    public StoreStatus Previous() => Step(forward: false);

    private StoreStatus Step(bool forward)
    {
        if (!HasCurrent) return StoreStatus.Ok;
        var key = _key;
        if (_tree.Version != _positionedAt)
            return Guard(() => Position(key, forward ? SeekRelation.GreaterThan : SeekRelation.LessThan, prefix: false));
        return Guard(() =>
        {
            var (leaf, at) = _path[^1];
            _path[^1] = (leaf, forward ? at + 1 : at - 1);
            Settle(forward);
        });
    }

    internal StoreStatus Guard(Action move, bool keepPosition = false)
    {
        try
        {
            move();
            return StoreStatus.Ok;
        }
        catch (TornPage)
        {
            if (!keepPosition) Clear();
            return StoreStatus.PermanentError;
        }
    }

    internal void Position(byte[] probe, SeekRelation relation, bool prefix)
    {
        if (prefix && !_tree.Order.PrefixNarrows(probe.Length))
        {
            Search(probe, relation);
            return;
        }
        Begin();
        if (_tree.ViewRoot.IsEmpty) return;
        // GreaterThan and LessOrEqual find the first entry above the probe; the others the first at or above it. A
        // separator s heads the keys at or above it; a prefix at or below the probe's can still precede s, so the
        // descent toward the first entry at or above a prefix counts only the separators strictly below it.
        bool above = relation is SeekRelation.GreaterThan or SeekRelation.LessOrEqual;
        var search = new KeySearch.KeyProbe(_tree.Order, probe, prefix);   // the probe prepared once for the seek
        Seat(_tree.Load(_tree.ViewRoot), search, internalOrEqual: above || !prefix, leafOrEqual: above);
        switch (relation)
        {
            case SeekRelation.Equal:
                if (HasCurrent && search.Against(_key) != 0) Clear();
                break;
            case SeekRelation.LessThan or SeekRelation.LessOrEqual:
                StepBackFromSeat();
                break;
        }
    }

    /// <summary>The sequential search of §2023:14.9.41.4 GR17 c) and d), for a prefix whose order a binary search cannot
    /// narrow (<see cref="IKeyOrder.PrefixNarrows"/>: a partial key under a locale-based sequence), bounded at the
    /// primary level. The tree's high-water marks give the probe's bound B
    /// (<see cref="IKeyOrder.BoundOf"/>): an entry whose leading level-1 weights are below B has a truncation below
    /// the probe, one above B a truncation above it. So the search starts where GR17's would first meet an entry that
    /// can qualify (at the first entry at or above B for EQUAL and the GREATER relations, at the last at or below B
    /// for the LESS ones) and walks entry by entry in its direction, the exact GR17 comparison
    /// (<see cref="IKeyOrder.ComparePrefix"/>) deciding, only through the run of entries that tie B: the first entry
    /// past the run is the answer of GREATER and NOT LESS (its truncation is above the probe) and of LESS and NOT
    /// GREATER (below it), and ends EQUAL with no entry (GR17 e) 2., every entry beyond it differing too). An empty
    /// bound (the marks leave no margin) makes the run the whole tree: GR17's search from the first (or the last)
    /// entry, exactly as written.</summary>
    private void Search(byte[] probe, SeekRelation relation)
    {
        Begin();
        if (_tree.ViewRoot.IsEmpty) return;
        var root = _tree.Load(_tree.ViewRoot);
        var bound = new KeySearch.BoundProbe(_tree.Order, _tree.Order.BoundOf(probe, root.Marks));
        bool forward = relation is SeekRelation.Equal or SeekRelation.GreaterThan or SeekRelation.GreaterOrEqual;
        // Forward: the first entry at or above B. Reverse: the first entry above B, then one back.
        Seat(root, bound, internalOrEqual: !forward, leafOrEqual: !forward);
        if (!forward) StepBackFromSeat();
        var exact = new KeySearch.KeyProbe(_tree.Order, probe, prefix: true);   // GR17's comparison, its probe prepared once for the walk
        while (HasCurrent)
        {
            if (bound.Against(_key) != 0)
            {
                if (relation == SeekRelation.Equal) Clear();
                return;
            }
            int c = exact.Against(_key);
            bool satisfied = relation switch
            {
                SeekRelation.Equal => c == 0,
                SeekRelation.GreaterThan => c > 0,
                SeekRelation.GreaterOrEqual => c >= 0,
                SeekRelation.LessThan => c < 0,
                _ => c <= 0,
            };
            if (satisfied) return;
            var (leaf, at) = _path[^1];
            _path[^1] = (leaf, forward ? at + 1 : at - 1);
            Settle(forward);
        }
    }

    /// <summary>Descend from <paramref name="root"/> to the first entry the probe does not count as below it, counting
    /// equal keys too where <paramref name="internalOrEqual"/> (in an internal node) or <paramref name="leafOrEqual"/>
    /// (in the leaf) says so, and settle forward onto it (no current entry past the last).</summary>
    private void Seat<TProbe>(BTreeNode root, scoped in TProbe probe, bool internalOrEqual, bool leafOrEqual) where TProbe : KeySearch.IProbe, allows ref struct
    {
        var node = root;
        while (!node.IsLeaf)
        {
            if (_path.Count > BTree.MaxDepth) throw new TornPage(PageCheck.ChecksumFails);
            int child = KeySearch.Bound(node.Keys, probe, internalOrEqual);
            _path.Add((node, child));
            node = _tree.Load(node.Children[child]);
        }
        _path.Add((node, KeySearch.Bound(node.Keys, probe, leafOrEqual)));
        Settle(forward: true);
    }

    /// <summary>From a seat on the first entry above what a LESS relation takes, the entry before it: the last entry
    /// when the seat fell past the end.</summary>
    private void StepBackFromSeat()
    {
        if (HasCurrent)
        {
            var (leaf, at) = _path[^1];
            _path[^1] = (leaf, at - 1);
            Settle(forward: false);
        }
        else PositionLast();
    }

    internal void PositionFirst()
    {
        Begin();
        if (_tree.ViewRoot.IsEmpty) return;
        Descend(_tree.ViewRoot, leftmost: true);
        Settle(forward: true);
    }

    internal void PositionLast()
    {
        Begin();
        if (_tree.ViewRoot.IsEmpty) return;
        Descend(_tree.ViewRoot, leftmost: false);
        Settle(forward: false);
    }

    private void Begin()
    {
        Clear();
        _positionedAt = _tree.Version;
    }

    private void Clear()
    {
        _path.Clear();
        HasCurrent = false;
        _key = [];
    }

    /// <summary>From a leaf position that may lie past either end of its leaf, move to the nearest entry in the
    /// direction of travel, crossing leaves (empty ones included) through the path.</summary>
    private void Settle(bool forward)
    {
        while (true)
        {
            var (leaf, at) = _path[^1];
            if (at >= 0 && at < leaf.Keys.Count)
            {
                HasCurrent = true;
                _key = leaf.Keys[at];
                return;
            }
            if (!(forward ? CrossForward() : CrossBackward()))
            {
                Clear();
                return;
            }
        }
    }

    private bool CrossForward()
    {
        _path.RemoveAt(_path.Count - 1);
        while (_path.Count > 0)
        {
            var (node, at) = _path[^1];
            if (at + 1 < node.Children.Count)
            {
                _path[^1] = (node, at + 1);
                Descend(node.Children[at + 1], leftmost: true);
                return true;
            }
            _path.RemoveAt(_path.Count - 1);
        }
        return false;
    }

    private bool CrossBackward()
    {
        _path.RemoveAt(_path.Count - 1);
        while (_path.Count > 0)
        {
            var (node, at) = _path[^1];
            if (at > 0)
            {
                _path[^1] = (node, at - 1);
                Descend(node.Children[at - 1], leftmost: false);
                return true;
            }
            _path.RemoveAt(_path.Count - 1);
        }
        return false;
    }

    private void Descend(BTreeChild from, bool leftmost)
    {
        var node = _tree.Load(from);
        while (!node.IsLeaf)
        {
            if (_path.Count > BTree.MaxDepth) throw new TornPage(PageCheck.ChecksumFails);
            int child = leftmost ? 0 : node.Children.Count - 1;
            _path.Add((node, child));
            node = _tree.Load(node.Children[child]);
        }
        _path.Add((node, leftmost ? 0 : node.Keys.Count - 1));
    }
}
