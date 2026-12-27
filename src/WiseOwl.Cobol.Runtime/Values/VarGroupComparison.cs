// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>The §2023:8.8.4.2.17 comparison of two compatible groups, one or both of which is a variable-length group,
/// each operand its <see cref="CobolVarGroup"/> carrier in its own shape.</summary>
[GeneratedCodeCallable]
public static class VarGroupComparison
{
    /// <summary>ISO §2023:8.8.4.2.17: the comparison of two compatible groups, one or both of which is a
    /// variable-length group: it "proceeds from left to right as described under 8.8.4.2.7,
    /// Comparison of alphanumeric operands except that — when corresponding tables are encountered, they are
    /// compared as described in 14.6.9.3, Comparing two tables — when corresponding dynamic-length elementary items
    /// are encountered, the length is determined as described in 8.5.1.10.4 … After comparison of corresponding
    /// tables or dynamic-length elementary items, comparison continues with the next data item in each of the
    /// compatible groups."
    /// <para>Each operand is its carrier in its own shape (<paramref name="aShape"/>, <paramref name="bShape"/>; a
    /// fixed-length group is its record image with no components), and the pair's correspondence
    /// (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>, the same walk that decided the pair compatible) gives the corresponding
    /// items. The material between two of them lies at the same relative positions in both groups, so it is compared
    /// stretch by stretch; each corresponding pair is then compared as one §2023:8.8.4.2.7 comparison, the shorter side
    /// extended with the spaces a MOVE would fill the longer one with: exactly both "except" clauses for a dynamic-length item (§2023:8.5.1.10.4, "treated as a
    /// fixed-length data item whose length is the dynamic-length elementary item's current length") and for two tables
    /// of elementary or fixed-length elements, whose element-by-element comparison "until … the last element of the
    /// table with the smallest current capacity has been compared", then "each successive remaining element of the
    /// larger table with spaces" (§2023:14.6.9.3), is the comparison of their concatenated occurrences. A table of
    /// variable-length elements is compared element by element in fact, each pair of elements by this same rule and
    /// each remaining element against spaces. After the last pair the two groups' remaining material is compared as it
    /// lies in their contiguous images: a dynamic-capacity table beyond the shorter group's end against spaces, the
    /// "space-filled fixed-length table" §2023:8.5.1.12.2 makes correspond to it.</para>
    /// <para><paramref name="collation"/> is the alphanumeric program collating sequence when it is not native
    /// (§2023:8.8.4.2.7), null otherwise.</para></summary>
    /// <param name="a">The content of the first group.</param>
    /// <param name="aShape">The description of the first group's elements.</param>
    /// <param name="b">The content of the second group.</param>
    /// <param name="bShape">The description of the second group's elements.</param>
    /// <param name="collation">The alphanumeric program collating sequence, or null for the native one.</param>
    /// <returns>&lt;0, 0 or &gt;0 as <paramref name="a"/> is less than, equal to or greater than <paramref name="b"/>.</returns>
    [GeneratedCodeCallable]
    public static int Compare(CobolVarGroup a, GroupAtom[] aShape, CobolVarGroup b, GroupAtom[] bShape,
        CobolCollation? collation = null)
    {
        var (first, second, pairs) = VarGroupGeometry.Correspondence(aShape, bShape);
        var ga = VarGroupGeometry.Of(first);
        var gb = VarGroupGeometry.Of(second);
        int prevA = 0, prevB = 0;
        foreach (var (pa, pb) in pairs)
        {
            string ra = ga.FixedSlice(a, prevA, pa), rb = gb.FixedSlice(b, prevB, pb);
            int c = CompareRun(ra.Length < rb.Length ? gb.Extending(ra, rb.Length, prevB) : ra,
                rb.Length < ra.Length ? ga.Extending(rb, ra.Length, prevA) : rb, collation);
            if (c != 0) return c;
            c = VarGroupGeometry.ByElement(first[pa], second[pb])
                ? CompareElements(ga.Occurrences(a, pa) ?? [], VarGroupGeometry.ElementShape(first[pa]),
                                  gb.Occurrences(b, pb) ?? [], VarGroupGeometry.ElementShape(second[pb]), collation)
                : CompareContent(ga.Content(a, pa) ?? "", first[pa], gb.Content(b, pb) ?? "", second[pb], collation);
            if (c != 0) return c;
            (prevA, prevB) = (pa + 1, pb + 1);
        }
        string ta = ga.Contiguous(a, prevA), tb = gb.Contiguous(b, prevB);
        if (ta.Length < tb.Length) ta += gb.ContiguousSpaces(b, prevB)[ta.Length..];
        else if (tb.Length < ta.Length) tb += ga.ContiguousSpaces(a, prevA)[tb.Length..];
        return CompareRun(ta, tb, collation);
    }

    /// <summary>§2023:14.6.9.3 over two tables of which at least one holds variable-length elements: correspondingly
    /// numbered elements compared as two compatible groups (<see cref="Compare"/>), then each remaining element of the
    /// larger table against spaces, an element compared with the empty carrier, every part of which is spaces.</summary>
    private static int CompareElements(CobolVarGroup[] a, GroupAtom[] aShape, CobolVarGroup[] b, GroupAtom[] bShape,
        CobolCollation? collation)
    {
        for (int i = 0; i < Math.Max(a.Length, b.Length); i++)
        {
            int c = i >= b.Length ? Compare(a[i], aShape, CobolVarGroup.Empty, aShape, collation)
                : i >= a.Length ? Compare(CobolVarGroup.Empty, bShape, b[i], bShape, collation)
                : Compare(a[i], aShape, b[i], bShape, collation);
            if (c != 0) return c;
        }
        return 0;
    }

    /// <summary>Two corresponding tables of fixed-length elements, or two dynamic-length items: what only the longer one has is
    /// compared with spaces (§2023:14.6.9.3, §2023:8.8.4.2.7), those a MOVE fills it with (<see cref="VarGroupGeometry.SpaceFill"/>).</summary>
    private static int CompareContent(string a, GroupAtom aItem, string b, GroupAtom bItem, CobolCollation? collation)
    {
        if (a.Length < b.Length) a += VarGroupGeometry.SpaceFill(bItem, a.Length, b.Length);
        else if (b.Length < a.Length) b += VarGroupGeometry.SpaceFill(aItem, b.Length, a.Length);
        return CompareRun(a, b, collation);
    }

    private static int CompareRun(string a, string b, CobolCollation? collation) =>
        collation is null ? CobolString.Compare(a, b) : CobolString.Compare(a, b, collation);
}
