// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The operand pairs a replacing action compares, in the order they are compared, found by the text-words they begin with. The first
/// one written that matches is taken (§2023:7.2.3.4 GR9d, §2023:7.2.4.4 GR8d): of the pairs that match at a text-word it is the one of the
/// lowest rank, and <see cref="At"/> finds it by the words of the text, so neither the number of pairs nor what the others have in common
/// counts at a word. A set is a value: the pairs of a REPLACE ALSO statement go before those of the active statement
/// (<see cref="Before"/>), which stays as it is for REPLACE LAST OFF (§2023:7.2.4.4 GR7).
/// </summary>
internal sealed class ReplacementSet
{
    /// <summary>A pair and its place in the order of comparison: the lowest is compared first. A rank names its pair within a set.</summary>
    public readonly record struct Ranked(int Rank, Replacement Pair);

    /// <summary>The pairs whose first text-words are the way to this node: the one that ends here, and those that go on.</summary>
    private sealed record Node(Ranked? Ends, ImmutableDictionary<TextWord, Node> Next)
    {
        public static readonly Node Empty = new(null, ImmutableDictionary.Create<TextWord, Node>(TextWordMatching.Instance));
    }

    /// <summary>The partial-words of one kind: each with its pair, and the lengths they have.</summary>
    private sealed record Parts(ImmutableDictionary<string, Ranked> Of, ImmutableSortedSet<int> Lengths)
    {
        public static readonly Parts Empty = new(ImmutableDictionary.Create<string, Ranked>(CobolNames.Comparer), []);

        public Parts With(string part, Ranked pair) => new(Of.SetItem(part, pair), Lengths.Add(part.Length));
    }

    /// <summary>No pair.</summary>
    public static readonly ReplacementSet Empty = new(Node.Empty, Parts.Empty, Parts.Empty, 0, 0);

    private readonly Node _whole;
    private readonly Parts _leading, _trailing;
    private readonly int _first;   // the lowest rank given

    private ReplacementSet(Node whole, Parts leading, Parts trailing, int first, int longest) =>
        (_whole, _leading, _trailing, _first, Longest) = (whole, leading, trailing, first, longest);

    /// <summary>The set of <paramref name="pairs"/>, compared in the order written.</summary>
    public static ReplacementSet Of(IReadOnlyList<Replacement> pairs) => Empty.Before(pairs);

    /// <summary>No pair can match.</summary>
    public bool IsEmpty => Longest == 0;

    /// <summary>The most text-words a pair compares.</summary>
    public int Longest { get; }

    /// <summary>This set with <paramref name="pairs"/> compared before its own.</summary>
    public ReplacementSet Before(IReadOnlyList<Replacement> pairs)
    {
        var (whole, leading, trailing, first, longest) = (_whole, _leading, _trailing, _first, Longest);
        for (int i = pairs.Count - 1; i >= 0; i--)   // the last first, so that of two equal operands the one compared first stands
        {
            var pair = pairs[i];
            if (pair.From.Count == 0) continue;      // an empty operand cannot match
            longest = Math.Max(longest, pair.From.Count);
            var ranked = new Ranked(--first, pair);
            switch (pair.Kind)
            {
                case ReplaceKind.Whole: whole = With(whole, ranked); break;
                case ReplaceKind.Leading: leading = leading.With(pair.From[0].Value, ranked); break;
                default: trailing = trailing.With(pair.From[0].Value, ranked); break;
            }
        }
        return new(whole, leading, trailing, first, longest);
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

    /// <summary>The pair that replaces the text beginning at word <paramref name="at"/> of <paramref name="words"/>, or null.
    /// <paramref name="barred"/> names, by its offset, a word that no pair matches, whole or in part.</summary>
    public Ranked? At(List<TextWord> words, int at, Func<int, bool>? barred)
    {
        if (barred?.Invoke(words[at].Start) == true) return null;
        Ranked? found = null;
        void Consider(Ranked? pair)
        {
            if (pair is { } candidate && (found is not { } best || candidate.Rank < best.Rank)) found = candidate;
        }
        var node = _whole;
        for (int k = at; k < words.Count && (k == at || barred?.Invoke(words[k].Start) != true) && node.Next.TryGetValue(words[k], out node!); k++)
            Consider(node.Ends);
        if (_leading.Lengths.Count > 0 || _trailing.Lengths.Count > 0)
        {
            string word = words[at].Value;
            foreach (int length in _leading.Lengths)
                if (length <= word.Length && _leading.Of.TryGetValue(word[..length], out var pair)) Consider(pair);
            foreach (int length in _trailing.Lengths)
                if (length <= word.Length && _trailing.Of.TryGetValue(word[^length..], out var pair)) Consider(pair);
        }
        return found;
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
