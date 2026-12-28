// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Node = WiseOwl.Cobol.Frontend.Preprocessor.ReplacementSet.Node;
using Ranked = WiseOwl.Cobol.Frontend.Preprocessor.ReplacementSet.Ranked;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The pairs of a <see cref="ReplacementSet"/> matched against the text-words of one text, from the left to the right. The text at a word is followed through the tree of the
/// operands as far as they go. Where the next word asked about lies inside the text just followed, that text is known: it is a part of an operand, and how far the operands go from
/// that place of an operand is found once for the set (<see cref="ReplacementDescents"/>). So a word of the text is compared once, however often a long operand nearly matches.
/// </summary>
internal sealed class ReplacementScan(ReplacementSet set, IReadOnlyList<TextWord> words, Func<int, bool>? barred)
{
    private OperandWalk _walk = new(set.Whole, words, barred);
    private int _reported;   // of the words compared again

    /// <summary>The words of the text compared with an operand's, counted as often as they were.</summary>
    internal long Compared => _walk.Compared;

    /// <summary>The pair that replaces the text beginning at word <paramref name="at"/>, or null. A later call asks about a later word.</summary>
    public Ranked? At(int at)
    {
        if (barred?.Invoke(words[at].Start) == true) return null;
        int again = _walk.Repeated - _reported;
        _reported = _walk.Repeated;
        var found = _walk.From(at, set.Descents(again)).Best;
        if (set.Leading.Lengths.Count == 0 && set.Trailing.Lengths.Count == 0) return found;

        string word = words[at].Value;
        foreach (int length in set.Leading.Lengths)
            if (length <= word.Length && set.Leading.Of.TryGetValue(word[..length], out var pair)) found = First(found, pair);
        foreach (int length in set.Trailing.Lengths)
            if (length <= word.Length && set.Trailing.Of.TryGetValue(word[^length..], out var pair)) found = First(found, pair);
        return found;
    }

    /// <summary>The one of two pairs that is compared first.</summary>
    internal static Ranked? First(Ranked? one, Ranked? other) => one is { } a && (other is not { } b || a.Rank < b.Rank) ? one : other;
}

/// <summary>How far the operands go from a word of a text: <see cref="Depth"/> words, to <see cref="Node"/>, and the pair of the lowest rank whose operand ends on the way.</summary>
internal readonly record struct Descent(Node Node, int Depth, Ranked? Best);

/// <summary>The descents (<see cref="Descent"/>) from the words of one text, the text of a program or an operand, asked from the left to the right.</summary>
internal struct OperandWalk(Node root, IReadOnlyList<TextWord> words, Func<int, bool>? barred)
{
    // The descent that went furthest: from word _start to before word _end.
    private int _start, _end;
    private Descent _furthest;

    /// <summary>How many times a word was compared that an earlier descent had compared.</summary>
    public int Repeated { get; private set; }

    /// <summary>How many times a word was compared.</summary>
    public long Compared { get; private set; }

    /// <summary>The descent from word <paramref name="at"/>, which no pair is barred from.</summary>
    /// <param name="at">The word; not before that of an earlier call.</param>
    /// <param name="known">The descents inside the operands, or null to compare every word.</param>
    public Descent From(int at, ReplacementDescents? known)
    {
        var descent = new Descent(root, 0, null);
        if (known is not null && at < _end)
        {
            var inside = known.Inside(_furthest, at - _start);
            if (at + inside.Depth < _end) return inside;      // it ends before the words compared do
            descent = known.Beginning(inside, _end - at);     // the words compared are its beginning: go on after them
        }
        int next = at + descent.Depth;
        while (next < words.Count && (next == at || barred?.Invoke(words[next].Start) != true))
        {
            Compared++;
            if (!descent.Node.Next.TryGetValue(words[next], out var node)) break;
            if (next++ < _end) Repeated++;
            descent = new(node, next - at, ReplacementScan.First(descent.Best, node.Ends));
        }
        if (next > _end) (_start, _end, _furthest) = (at, next, descent);
        return descent;
    }
}

/// <summary>How far the operands of a set go from each word inside an operand, for all the operands: found from the left to the right in all of them at once, since the descent from a
/// word of one is known from that of a word of another only where the second word stands further to the left.</summary>
internal sealed class ReplacementDescents
{
    /// <summary>One way through the tree to a node that no operand goes on from: the descent to each of its nodes, the root first, and the descent from each of its words.</summary>
    private sealed record Way(Descent[] To, Descent[] From);

    // The way each node is on. A node is known by its reference.
    private readonly Dictionary<Node, Way> _wayOf = new(ReferenceEqualityComparer.Instance);

    public ReplacementDescents(Node root)
    {
        var walks = new List<(Way Way, OperandWalk Walk)>();
        foreach (var (nodes, words) in Ways(root))
        {
            var to = new Descent[nodes.Count];
            to[0] = new(root, 0, null);
            for (int k = 1; k < to.Length; k++) to[k] = new(nodes[k], k, ReplacementScan.First(to[k - 1].Best, nodes[k].Ends));
            var way = new Way(to, new Descent[words.Count]);
            for (int k = to.Length - 1; k > 0 && _wayOf.TryAdd(nodes[k], way); k--) { }   // the nodes above one that is on another way are on it too
            walks.Add((way, new OperandWalk(root, words, null)));
        }
        for (int at = 1; walks.Count > 0; at++)
        {
            walks.RemoveAll(w => w.Way.From.Length <= at);
            for (int i = 0; i < walks.Count; i++)
            {
                var (way, walk) = walks[i];
                way.From[at] = walk.From(at, this);
                walks[i] = (way, walk);
            }
        }
    }

    /// <summary>The descent from word <paramref name="at"/>, not the first, of the text that <paramref name="outer"/> compared, or further where the way that <paramref name="outer"/> is on
    /// goes on.</summary>
    public Descent Inside(Descent outer, int at) => _wayOf[outer.Node].From[at];

    /// <summary>The first <paramref name="depth"/> words of <paramref name="descent"/>, one at least.</summary>
    public Descent Beginning(Descent descent, int depth) => _wayOf[descent.Node].To[depth];

    /// <summary>The nodes and the words of each way from <paramref name="root"/> to a node nothing goes on from.</summary>
    private static IEnumerable<(List<Node> Nodes, List<TextWord> Words)> Ways(Node root)
    {
        var nodes = new List<Node>();
        var words = new List<TextWord>();
        var pending = new Stack<(Node Node, int Depth, TextWord Word)>([(root, 0, default)]);
        while (pending.TryPop(out var at))
        {
            nodes.RemoveRange(at.Depth, nodes.Count - at.Depth);
            nodes.Add(at.Node);
            if (at.Depth > 0)
            {
                words.RemoveRange(at.Depth - 1, words.Count - at.Depth + 1);
                words.Add(at.Word);
                if (at.Node.Next.IsEmpty) yield return ([.. nodes], [.. words]);
            }
            foreach (var (word, node) in at.Node.Next) pending.Push((node, at.Depth + 1, word));
        }
    }
}
