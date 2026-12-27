// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Collation;

/// <summary>
/// The materialized sort key of one text under one <see cref="Collator"/> (UTS #10 S3 "form sort key"): the
/// non-zero weights of each level in order, <see cref="Primary"/>, secondary, the case level
/// when the collator has one, tertiary and, under <see cref="AlternateHandling.Shifted"/> (or on a table
/// with tailored quaternary weights), quaternary, compared level by level, a shorter level sorting before
/// a longer one it prefixes. Two keys built by the same collator order exactly as
/// <see cref="Collator.Compare(ReadOnlySpan{char},ReadOnlySpan{char})"/> orders their texts; build keys once when a text is compared many
/// times (a SORT of many records, an index).
/// </summary>
public sealed class CollationKey : IComparable<CollationKey>, IEquatable<CollationKey>
{
    // The levels in comparison order, by level number: the four weight levels, the case level between 2 and 3.
    private static readonly int[] s_order = [1, 2, Collator.CaseLevelNumber, 3, 4];

    private readonly int[]?[] _byLevel;      // indexed by level number (1-4, Collator.CaseLevelNumber); null = not carried
    private readonly string? _identical;

    internal CollationKey(int[]?[] byLevel, string? identical, Collator collator)
    {
        _byLevel = byLevel;
        _identical = identical;
        Collator = collator;
    }

    /// <summary>The collator that built this key: keys are comparable only within one collator.</summary>
    public Collator Collator { get; }

    /// <summary>Level-1 weights (base letters).</summary>
    public IReadOnlyList<int> Primary => Weights(1);

    /// <summary>The weights of a level (1-based): a small, allocation-free view.</summary>
    /// <param name="level">The level's number; a level the collator does not compare, or no level at all, has no
    /// weights.</param>
    public ReadOnlySpan<int> Level(int level) => (uint)level < (uint)_byLevel.Length && _byLevel[level] is { } weights ? weights : [];

    private int[] Weights(int level) => _byLevel[level] ?? [];

    /// <summary>Level-by-level lexicographic comparison; at <see cref="CollationStrength.Identical"/> the NFD code
    /// point sequence breaks the last tie. Keys from different collators are not comparable (an ArgumentException).</summary>
    /// <param name="other">A key of the same collator; null sorts first.</param>
    public int CompareTo(CollationKey? other)
    {
        if (other is null) return 1;
        if (!ReferenceEquals(Collator, other.Collator))
            throw new ArgumentException("collation keys built by different collators are not comparable", nameof(other));
        foreach (int level in s_order)
        {
            int c = Level(level).SequenceCompareTo(other.Level(level));
            if (c != 0) return c < 0 ? -1 : 1;
        }
        if (_identical is not null || other._identical is not null)
            return Collator.CompareCodePoints(_identical ?? "", other._identical ?? "");
        return 0;
    }

    /// <summary>Whether both keys are of one collator and compare equal.</summary>
    /// <param name="other">The other key; null, or a key of another collator, is not equal.</param>
    public bool Equals(CollationKey? other) => other is not null && ReferenceEquals(Collator, other.Collator) && CompareTo(other) == 0;

    /// <inheritdoc/>
    public override bool Equals(object? obj) => obj is CollationKey k && Equals(k);

    public override int GetHashCode()
    {
        var h = new HashCode();
        foreach (int level in s_order)
            foreach (int w in Level(level)) h.Add(w);
        h.Add(_identical);
        return h.ToHashCode();
    }

    public override string ToString()
    {
        var sb = new System.Text.StringBuilder();
        bool first = true;
        foreach (int level in s_order)
        {
            if (_byLevel[level] is not { } weights) continue;
            if (!first) sb.Append(" | ");
            first = false;
            foreach (int w in weights) sb.Append(w.ToString("X")).Append(' ');
        }
        return sb.ToString().TrimEnd();
    }
}
