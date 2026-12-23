// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary><see cref="Count"/> elementary items of one description, the first at bit <see cref="Start"/> and each next one
/// <see cref="Stride"/> bits after the one before it.</summary>
/// <param name="Item">The data description entry that describes them; the entry of the table when <paramref name="Table"/> is given.</param>
/// <param name="Table">Null for elementary items. Otherwise each of the <paramref name="Count"/> things is a dynamic-capacity table.</param>
/// <param name="Start">The first one's relative bit position.</param>
/// <param name="Bits">The length of one in bits.</param>
/// <param name="Stride">The distance between two consecutive ones in bits; 0 when there is one.</param>
/// <param name="Count">How many there are, at least one.</param>
internal readonly record struct ElementaryRun(DataItem Item, DynamicTableLayout? Table, long Start, long Bits, long Stride, long Count);

/// <summary>A dynamic-capacity table inside a layout: the layout of one occurrence.</summary>
internal sealed record DynamicTableLayout(ElementaryLayout Element);

/// <summary>
/// ⛔ THE ELEMENTARY ITEMS OF A DATA DESCRIPTION, EACH AT ITS PLACE: what ISO §2023:8.5.3.1 (§2014:8.5.3, §2002:8.5.3) compares of two type
/// declarations, "for each elementary item in one type declaration there is a corresponding elementary item in the other type
/// declaration, starting at the same relative byte or bit position and having the same length in bytes or bits".
/// <para>⛔ A TABLE'S OCCURRENCES ARE ITEMS. "Elements of tables may be elementary items or groups" (§2023:8.5.1.3.3), and "all data
/// description clauses associated with an item whose description includes an OCCURS clause apply to each occurrence of the item described"
/// (§2023:13.18.38.4 GR1). So <c>05 G OCCURS 3. 10 F PIC X(2).</c> has three elementary items, at characters 1, 3 and 5, and corresponds to
/// <c>05 F PIC X(2) OCCURS 3.</c> and to three entries <c>PIC X(2)</c>, never to one <c>PIC X(2)</c> nor to two. The OCCURS clause itself is
/// not one of the clauses the rule compares: it counts only through the items it makes.</para>
/// <list type="bullet">
/// <item>A table with the DEPENDING phrase has the occurrences of its physical capacity, integer-2: "This does not imply that the length of
/// the subject of the entry is variable, but that the number of occurrences is variable" (§2023:13.18.38.4 GR7), and an occurs-depending
/// argument passed by reference has its "maximum length" (§2023:14.8.2.2). So integer-1 and data-name-1 make no difference.</item>
/// <item>A dynamic-capacity table's occurrences have no fixed number and no fixed place, so it corresponds only to a
/// dynamic-capacity table at the same place whose occurrences correspond. The FROM, TO and INITIALIZED phrases make no difference: they
/// say how many occurrences the table starts with, and a TO value that "may be exceeded with a nonfatal exception" (§2023:8.5.1.9.1), never
/// which items it has.</item>
/// </list>
/// <para>The item an elementary type's TYPE subject is, and a group subject, are measured at one occurrence: an OCCURS clause written on the
/// subject is the subject's own, since a type declaration is a level-1 entry, which has none (§2023:13.18.38.3 SR1a).</para>
/// <para>The positions are <see cref="BitLayout"/>'s, the one §2023:8.5.1.6.3 placement. Tables stay folded (a table of a million occurrences is
/// one node), and <see cref="Runs()"/> unfolds them only as far as a comparison asks.</para>
/// </summary>
internal sealed class ElementaryLayout
{
    private abstract record Node(long Start);

    /// <summary>One run; <see cref="Node.Start"/> places its first item.</summary>
    private sealed record Leaf(ElementaryRun Run) : Node(Run.Start);

    /// <summary>A table whose occurrences hold more than one run, each occurrence's nodes placed relative to it.</summary>
    private sealed record Loop(long Start, long Stride, int Count, IReadOnlyList<Node> Body) : Node(Start);

    private readonly IReadOnlyList<Node> _nodes;

    private ElementaryLayout(IReadOnlyList<Node> nodes) => _nodes = nodes;

    /// <summary>The layout of <paramref name="description"/>, or null when an item of it cannot be placed (an unmodelled overlay chain): a
    /// description whose geometry is unknown corresponds to no other.</summary>
    public static ElementaryLayout? Of(DataItem description) =>
        Occurrence(description) is { } nodes ? new ElementaryLayout(nodes) : null;

    /// <summary>The nodes of one occurrence of <paramref name="item"/>, placed relative to it.</summary>
    private static List<Node>? Occurrence(DataItem item)
    {
        if (item.Children.Count == 0) return [new Leaf(new ElementaryRun(item, null, 0, BitLayout.WidthBits(item), 0, 1))];
        var nodes = new List<Node>();
        int[] starts = BitLayout.ChildStarts(item);
        for (int i = 0; i < starts.Length; i++)
        {
            var child = item.Children[i];
            if (starts[i] < 0 || Occurrence(child) is not { } one) return null;
            if (child.IsDynamicTable)
                nodes.Add(new Leaf(new ElementaryRun(child, new DynamicTableLayout(new ElementaryLayout(one)),
                    starts[i], BitLayout.WidthBits(child), 0, 1)));
            else if (child.Occurs is { } n and > 1) nodes.Add(Table(one, starts[i], BitLayout.StrideBits(child), n));
            else nodes.AddRange(one.Select(node => At(node, starts[i])));
        }
        return nodes;
    }

    /// <summary><paramref name="count"/> occurrences of <paramref name="one"/>. An occurrence that is one evenly spaced run filling the
    /// distance to the next occurrence makes one longer run.</summary>
    private static Node Table(List<Node> one, long start, long stride, int count) =>
        one is [Leaf { Run: var run }] && (run.Count == 1 || run.Stride * run.Count == stride)
            ? new Leaf(run with { Start = start + run.Start, Stride = run.Count == 1 ? stride : run.Stride, Count = run.Count * count })
            : new Loop(start, stride, count, one);

    private static Node At(Node node, long offset) => node switch
    {
        Leaf { Run: var run } => new Leaf(run with { Start = run.Start + offset }),
        Loop loop => loop with { Start = loop.Start + offset },
        _ => throw new ArgumentOutOfRangeException(nameof(node), node, "a layout node with no placement"),
    };

    /// <summary>Every run of the description, in the order of the entries and their occurrences.</summary>
    public IEnumerable<ElementaryRun> Runs() => Runs(_nodes, 0);

    private static IEnumerable<ElementaryRun> Runs(IReadOnlyList<Node> nodes, long offset)
    {
        foreach (var node in nodes)
            switch (node)
            {
                case Leaf { Run: var run }:
                    yield return run with { Start = run.Start + offset };
                    break;
                case Loop loop:
                    for (int i = 0; i < loop.Count; i++)
                        foreach (var run in Runs(loop.Body, offset + loop.Start + i * loop.Stride))
                            yield return run;
                    break;
            }
    }

    /// <summary>§2023:8.5.3.1's correspondence of two descriptions: the same number of elementary items, each at the position and of the length of
    /// its counterpart, and each pair the <paramref name="same"/>. A pair of entries is asked once, however many occurrences it has.</summary>
    public bool CorrespondsTo(ElementaryLayout other, Func<DataItem, DataItem, bool> same)
    {
        var asked = new Dictionary<(DataItem, DataItem), bool>();
        return Corresponds(this, other, (x, y) =>
            asked.TryGetValue((x, y), out bool known) ? known : asked[(x, y)] = same(x, y));
    }

    private static bool Corresponds(ElementaryLayout a, ElementaryLayout b, Func<DataItem, DataItem, bool> same)
    {
        // Two descriptions of one shape correspond item by item exactly when their entries do, so no table is unfolded.
        if (SameShape(a._nodes, b._nodes)) return SameEntries(a._nodes, b._nodes, same);
        using var left = a.Runs().GetEnumerator();
        using var right = b.Runs().GetEnumerator();
        ElementaryRun x = default, y = default;
        while (true)
        {
            bool moreX = x.Count > 0 || left.MoveNext(), moreY = y.Count > 0 || right.MoveNext();
            if (!moreX || !moreY) return moreX == moreY;
            if (x.Count == 0) x = left.Current;
            if (y.Count == 0) y = right.Current;
            if (x.Start != y.Start || !SamePair(x, y, same)) return false;
            long both = x.Stride == y.Stride ? Math.Min(x.Count, y.Count) : 1;
            x = After(x, both);
            y = After(y, both);
        }
    }

    /// <summary>What is left of <paramref name="run"/> after its first <paramref name="count"/> items.</summary>
    private static ElementaryRun After(ElementaryRun run, long count) =>
        run with { Start = run.Start + count * run.Stride, Count = run.Count - count };

    private static bool SamePair(ElementaryRun x, ElementaryRun y, Func<DataItem, DataItem, bool> same) =>
        x.Bits == y.Bits
        && (x.Table, y.Table) switch
        {
            (null, null) => same(x.Item, y.Item),
            ({ } s, { } t) => Corresponds(s.Element, t.Element, same),
            _ => false,
        };

    private static bool SameShape(IReadOnlyList<Node> a, IReadOnlyList<Node> b)
    {
        if (a.Count != b.Count) return false;
        for (int i = 0; i < a.Count; i++)
        {
            bool alike = (a[i], b[i]) switch
            {
                (Leaf { Run: var x }, Leaf { Run: var y }) => x.Start == y.Start && x.Stride == y.Stride && x.Count == y.Count,
                (Loop s, Loop t) => s.Start == t.Start && s.Stride == t.Stride && s.Count == t.Count && SameShape(s.Body, t.Body),
                _ => false,
            };
            if (!alike) return false;
        }
        return true;
    }

    /// <summary>The entries of two descriptions of one shape (<see cref="SameShape"/>), pair by pair.</summary>
    private static bool SameEntries(IReadOnlyList<Node> a, IReadOnlyList<Node> b, Func<DataItem, DataItem, bool> same)
    {
        for (int i = 0; i < a.Count; i++)
        {
            bool alike = (a[i], b[i]) switch
            {
                (Leaf { Run: var x }, Leaf { Run: var y }) => SamePair(x, y, same),
                (Loop s, Loop t) => SameEntries(s.Body, t.Body, same),
                _ => false,
            };
            if (!alike) return false;
        }
        return true;
    }
}
