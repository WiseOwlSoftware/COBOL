// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The operand pairs a replacing action compares, in the order they are compared, found by the text-words they begin with. The first
/// one written that matches is taken (§2023:7.2.3.4 GR9d, §2023:7.2.4.4 GR8d): of the pairs that match at a text-word it is the one of the
/// lowest rank, and a <see cref="ReplacementScan"/> finds it by the words of the text, so neither the number of pairs nor what the others have in common
/// counts at a word. A set is a value: the pairs of a REPLACE ALSO statement go before those of the active statement
/// (<see cref="Before"/>), which stays as it is for REPLACE LAST OFF (§2023:7.2.4.4 GR7).
/// </summary>
internal sealed class ReplacementSet
{
    /// <summary>A pair and its place in the order of comparison: the lowest is compared first. A rank names its pair within a set.</summary>
    public readonly record struct Ranked(int Rank, Replacement Pair);

    /// <summary>The pairs whose first text-words are the way to this node: the one that ends here, and those that go on.</summary>
    internal sealed record Node(Ranked? Ends, ImmutableDictionary<TextWord, Node> Next)
    {
        public static readonly Node Empty = new(null, ImmutableDictionary.Create<TextWord, Node>(TextWordMatching.Instance));
    }

    /// <summary>The partial-words of one kind: each with its pair, and the lengths they have.</summary>
    internal sealed record Parts(ImmutableDictionary<string, Ranked> Of, ImmutableSortedSet<int> Lengths)
    {
        public static readonly Parts Empty = new(ImmutableDictionary.Create<string, Ranked>(CobolNames.Comparer), []);

        public Parts With(string part, Ranked pair) => new(Of.SetItem(part, pair), Lengths.Add(part.Length));
    }

    /// <summary>No pair.</summary>
    public static readonly ReplacementSet Empty = new(Node.Empty, Parts.Empty, Parts.Empty, 0, 0, 0);

    private readonly int _first;   // the lowest rank given
    private readonly long _size;   // the text-words of all the pairs
    private long _repeated;
    private ReplacementDescents? _descents;

    private ReplacementSet(Node whole, Parts leading, Parts trailing, int first, int longest, long size) =>
        (Whole, Leading, Trailing, _first, Longest, _size) = (whole, leading, trailing, first, longest, size);

    /// <summary>The pairs that compare whole text-words.</summary>
    internal Node Whole { get; }

    /// <summary>The pairs that compare the leftmost characters of a text-word.</summary>
    internal Parts Leading { get; }

    /// <summary>The pairs that compare the rightmost characters of a text-word.</summary>
    internal Parts Trailing { get; }

    /// <summary>The set of <paramref name="pairs"/>, compared in the order written.</summary>
    public static ReplacementSet Of(IReadOnlyList<Replacement> pairs) => Empty.Before(pairs);

    /// <summary>No pair can match.</summary>
    public bool IsEmpty => Longest == 0;

    /// <summary>The most text-words a pair compares.</summary>
    public int Longest { get; }

    /// <summary>This set with <paramref name="pairs"/> compared before its own.</summary>
    public ReplacementSet Before(IReadOnlyList<Replacement> pairs)
    {
        var (whole, leading, trailing, first, longest, size) = (Whole, Leading, Trailing, _first, Longest, _size);
        for (int i = pairs.Count - 1; i >= 0; i--)   // the last first, so that of two equal operands the one compared first stands
        {
            var pair = pairs[i];
            if (pair.From.Count == 0) continue;      // an empty operand cannot match
            longest = Math.Max(longest, pair.From.Count);
            size += pair.From.Count;
            var ranked = new Ranked(--first, pair);
            switch (pair.Kind)
            {
                case ReplaceKind.Whole: whole = With(whole, ranked); break;
                case ReplaceKind.Leading: leading = leading.With(pair.From[0].Value, ranked); break;
                default: trailing = trailing.With(pair.From[0].Value, ranked); break;
            }
        }
        return new(whole, leading, trailing, first, longest, size);
    }

    private static Node With(Node root, Ranked pair)
    {
        var from = pair.Pair.From;
        var way = new Node[from.Count + 1];
        way[0] = root;
        for (int k = 0; k < from.Count; k++) way[k + 1] = way[k].Next.GetValueOrDefault(from[k], Node.Empty);
        var node = way[^1] with { Ends = pair };
        for (int k = from.Count - 1; k >= 0; k--) node = way[k] with { Next = way[k].Next.SetItem(from[k], node) };
        return node;
    }

    /// <summary>The matches of the pairs in <paramref name="words"/>, asked from the left to the right. <paramref name="barred"/> names, by its offset, a word that no pair matches,
    /// whole or in part.</summary>
    public ReplacementScan Over(IReadOnlyList<TextWord> words, Func<int, bool>? barred) => new(this, words, barred);

    /// <summary>How far the operands go from a word inside an operand, or null while it is not worth finding: when a text's words had to be compared again more often than the pairs have words
    /// (<paramref name="repeated"/> times more since the last question), the text nearly matches them over and over.</summary>
    internal ReplacementDescents? Descents(int repeated)
    {
        if (_descents is null && (_repeated += repeated) > _size) _descents = new ReplacementDescents(Whole);
        return _descents;
    }
}

/// <summary>Text-words that match (<see cref="TextWord.MatchesForReplacing"/>) as equal keys.</summary>
internal sealed class TextWordMatching : IEqualityComparer<TextWord>
{
    public static readonly TextWordMatching Instance = new();

    public bool Equals(TextWord x, TextWord y) => x.MatchesForReplacing(y);

    // The quotation symbol written does not count, so a literal is known by its content (§2023:7.2.3.4 GR9c); its case is Equals' to ask.
    public int GetHashCode(TextWord word) =>
        CobolNames.Comparer.GetHashCode(word.Kind == TextWordKind.Literal ? TextWordScanner.DecomposeLiteral(word.Value).Content : word.Value);
}
