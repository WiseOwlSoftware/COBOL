// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>The one walk of a subtree's nodes: every node at or under a root, through the generated description of each kind's state (<see cref="EmitShape.Describe"/>), so a
/// property added to a kind is walked by existing. <see cref="Closures"/> finds what a lambda reads with it and <see cref="LocalFunctionFrames"/> what a local function captures.
/// (<see cref="EmitAttribution"/> is the module walk that attributes each node to its family; the checker, the dump and the rewrite have walks of their own shape.)
/// <para>It walks nodes, never values: an <see cref="EmitValue"/> (a type, a member reference, a local, a label) holds no node, so the walk does not describe one. A body holds a
/// type under nearly every expression, and describing each would make this walk, run on every body the IL emitter prints, cost more for the types than for the nodes.</para></summary>
internal static class EmitWalk
{
    /// <summary>Every node of kind <typeparamref name="T"/> at or under <paramref name="root"/>, in walk order.</summary>
    public static List<T> Find<T>(EmitNode? root) where T : EmitNode
    {
        var found = new List<T>();
        Walk(root, node =>
        {
            if (node is T t) found.Add(t);
            return true;
        });
        return found;
    }

    /// <summary>Whether a node of kind <typeparamref name="T"/> stands at or under <paramref name="root"/>: the walk ends at the first.</summary>
    public static bool Holds<T>(EmitNode? root) where T : EmitNode
    {
        bool found = false;
        Walk(root, node => !(found |= node is T));
        return found;
    }

    /// <summary>Walk every node at or under <paramref name="root"/>, before its children; <paramref name="enter"/> says whether to walk under the node.</summary>
    public static void Walk(EmitNode? root, Func<EmitNode, bool> enter) => new Sink(enter).Child("", root);

    private sealed class Sink(Func<EmitNode, bool> enter) : IEmitShapeSink
    {
        public bool DescribesScalars => false;
        public void Begin(string kind) { }
        public void End() { }
        public void Scalar(string name, object? value) { }
        public void BeginList(string name, int count) { }
        public void EndList() { }
        public void ScalarItem(object? value) { }
        public void Item(object? node) => Child("", node);

        public void Child(string name, object? node)
        {
            if (node is not EmitNode n || !enter(n)) return;
            EmitShape.Describe(n, this);
        }
    }
}
