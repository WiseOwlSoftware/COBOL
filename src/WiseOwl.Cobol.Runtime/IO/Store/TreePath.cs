// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>One node on a path from the root of a <see cref="BTree"/> to a leaf: the node with the child taken (an internal node) or
/// the entry's position (the leaf), and the bytes the node's entries took when the path was walked.</summary>
internal readonly record struct TreeStep(BTreeNode Node, int Index, int Bytes);

/// <summary>A path from the root of a <see cref="BTree"/> to a leaf, root first.</summary>
internal sealed class TreePath
{
    private TreeStep[] _steps = new TreeStep[4];

    /// <summary>The number of nodes on the path.</summary>
    public int Count { get; private set; }

    /// <summary>The step <paramref name="level"/> levels below the root.</summary>
    public TreeStep this[int level] => _steps[level];

    /// <summary>Whether a node of the path is no node any more (<see cref="BTreeNode.IsGone"/>).</summary>
    public bool HasGone
    {
        get
        {
            foreach (ref readonly var step in _steps.AsSpan(0, Count))
                if (step.Node.IsGone) return true;
            return false;
        }
    }

    /// <summary>The last step: the leaf, once the path is walked.</summary>
    public TreeStep Last => _steps[Count - 1];

    /// <summary>Go down to <paramref name="node"/>, at <paramref name="index"/>. A path deeper than a tree can be is damage (a cycle of
    /// stamped pointers).</summary>
    public void Add(BTreeNode node, int index)
    {
        if (Count > BTree.MaxDepth) throw new TornPage(PageCheck.ChecksumFails);
        if (Count == _steps.Length) Array.Resize(ref _steps, 2 * Count);
        _steps[Count++] = new TreeStep(node, index, node.Bytes);
    }

    /// <summary>Be the path <paramref name="other"/> is, with a life of its own.</summary>
    public void Take(TreePath other)
    {
        Clear();
        if (_steps.Length < other.Count) _steps = new TreeStep[other._steps.Length];
        other._steps.AsSpan(0, other.Count).CopyTo(_steps);
        Count = other.Count;
    }

    /// <summary>Take <paramref name="index"/> in the last node.</summary>
    public void MoveLast(int index) => _steps[Count - 1] = _steps[Count - 1] with { Index = index };

    /// <summary>Go up one level.</summary>
    public void RemoveLast() => _steps[--Count] = default;

    /// <summary>No step.</summary>
    public void Clear()
    {
        while (Count > 0) RemoveLast();
    }
}
