// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The storage window of a level-66 <c>RENAMES data-name-2 THROUGH data-name-3</c> entry and the record's parts that tile it.
/// The alias is the record's storage window from data-name-2's first bit to data-name-3's last
/// (§2023:13.18.45.4 GR2: "an alphanumeric group item" over the record's storage), so it reads and writes as one elementary
/// alphanumeric item of the window's width.
/// <para>Every offset is the record's one offset walk (<see cref="RecordLayout.BitOffsetsInRootWithEveryIndexOne"/>): the window and its parts are measured on the basis the storage is laid out on, a redefiner at its target's offset
/// (§2023:13.18.44.4 GR1). The tiler keeps no walk of its own summing the earlier siblings' bytes: that would be a second statement of the
/// layout that the next layout rule would have to remember.</para>
/// <para>Every measure is in bits, the unit §2023:8.5.1.6.3 lays bit items in: an offset, a width (<see cref="RecordLayout.OccupiedBits"/>; a national
/// position is two bytes, D-N1), the stride of a table. A bit leaf measured in bytes, from the byte it begins in, seems to end before
/// it does (<c>PIC 1(8)</c> that begins at bit 4 reaches into a second byte), and legal source then "does not tile".</para>
/// </summary>
internal sealed class RenamesWindowTiler
{
    private readonly DataItem _owner;
    private readonly IReadOnlyDictionary<DataItem, long> _offsets;
    private WrittenExtent[]? _extents;   // the owner's leaves by the place they begin at, taken once its first window is tiled
    private long[] _furthest = [];       // over _extents, a tree of the furthest end beneath each node: which leaves reach a window

    /// <summary>A tiler over the record <paramref name="owner"/> belongs to: <paramref name="owner"/> is the record whose level-66
    /// entries are tiled, or the group a TYPEDEF's RENAMES was cloned onto (§2023:13.18.58.4 GR1). Offsets are measured from the
    /// record's own root either way; the parts are taken from <paramref name="owner"/>'s subtree.</summary>
    public RenamesWindowTiler(DataItem owner)
    {
        _owner = owner;
        _offsets = RecordLayout.BitOffsetsInRootWithEveryIndexOne(owner.Root);
    }

    /// <summary>Whether the record holds a bit item, so that its parts can share a byte.</summary>
    public bool HoldsBits => _holdsBits ??= _owner.Root.HasBitDescendant;

    private bool? _holdsBits;

    /// <summary>The storage area <paramref name="item"/> describes with all its occurrences, first and last bit in its record: the extents
    /// §2023:13.18.45.3 SR10 and SR11 measure.</summary>
    public (long Start, long End) ExtentOf(DataItem item) => (_offsets[item], RecordLayout.Plus(_offsets[item], RecordLayout.OccupiedBits(item)) - 1);

    /// <summary>A leaf of the owner with the table groups it stands in, outermost first, and the first and last bit of its storage with every occurrence of them; <paramref name="Written"/>, its
    /// place among the leaves in the order of the source.</summary>
    private sealed record WrittenExtent(DataItem Leaf, DataItem[] Tables, long Start, long End, int Written);

    /// <summary>A leaf's run of occurrences: <paramref name="Count"/> cells of <paramref name="Cell"/> bits, one every
    /// <paramref name="Stride"/> bits from <paramref name="Start"/>, at the occurrences <paramref name="Outer"/> of its table groups.</summary>
    private readonly record struct Run(DataItem Leaf, long Start, long Cell, long Stride, int Count, int[] Outer, int Written)
    {
        public long Bits => RecordLayout.Plus(RecordLayout.Product(Stride, Count - 1), Cell);
        public long End => Start + Bits - 1;
    }

    /// <summary>The distance in bits from one occurrence of <paramref name="table"/> to the next: a bit item's occurrences follow one another
    /// at the next bit position unless each is aligned (<see cref="BitLayout.StrideBits"/>).</summary>
    private static long StrideOf(DataItem table) =>
        BitLayout.IsBitItem(table) ? BitLayout.StrideBits(table) : RecordLayout.Product(table.ByteWidth, BitLayout.BitsPerCharacter);

    /// <summary>Tiles the bits <paramref name="first"/> to <paramref name="last"/> of the record with the owner's leaves into
    /// <paramref name="span"/>, in storage order; false when some bit of them belongs to no leaf and to no implicit filler.
    /// <para>Every leaf of the owner with its storage extent is a candidate, REDEFINES views included: a view reads the storage it
    /// overlays exactly as the redefined entry does (NC252A's <c>RDF8-5 THRU RDF8-6</c> lies inside a double redefinition of an
    /// OCCURS 36 table, and only those two views tile that window). Views are never counted twice because the tiling advances by
    /// what it covered.</para>
    /// <para>A leaf under an OCCURS GROUP lives once per occurrence of that GROUP. §2023:13.18.45.3 SR3 bars an
    /// OCCURS only on the three named operands, so a table may lie inside the window, and its elementary items repeat at the
    /// GROUP's stride: S4 of <c>05 ST OCCURS 2. 10 S4 PIC X.</c> is two cells, one per ST. The walk carries the enclosing table
    /// groups, and each leaf contributes one RUN per combination of their occurrences that the window reaches (a run = the leaf's
    /// own occurrences within one outer occurrence); only the occurrences the window intersects are visited, so a large
    /// table elsewhere in the record costs nothing. A table whose extent is not fixed (dynamic-capacity) lies outside every legal
    /// window (§2023:13.18.45.3 SR8) and is not entered.</para>
    /// <para>Greedy tiling: at each position take the longest whole leaf (or whole table cell) that starts exactly there and fits
    /// inside the window; else the most specific (narrowest) leaf cell containing the position, as a partial slice up to the
    /// window's end or the cell's end. Every candidate is addressable, because a part is a range of storage
    /// (<see cref="RenamesSpanPart"/>): a slice whose boundary falls on the odd byte of a national
    /// character, and an interior byte only half a national character covers (an alphanumeric REDEFINES view shorter than the
    /// national item it redefines), are bytes of the record's storage like any other, and the alias is "an alphanumeric group
    /// item" over that storage (§2023:13.18.45.4 GR2).</para>
    /// <para>The runs are taken in the order they begin, so a position is compared with the runs that hold it and not with every run of the
    /// window, and the leaves a window reaches are found by their place, so an entry costs its own window and not the record.</para>
    /// <para>IMPLICIT FILLER: where no leaf holds the position, the bits up to the next leaf are what §2023:8.5.1.6.3 generates to reach the
    /// next byte boundary (after a run of bit items, between the occurrences of an ALIGNED table). They are bits of the area
    /// and of no part, and there are fewer than eight of them.</para></summary>
    public bool Tile(long first, long last, List<RenamesSpanPart> span)
    {
        var runs = new List<Run>();
        foreach (var extent in ExtentsIn(first, last)) AddRuns(extent, 0, 0, []);
        // By the place they begin at; of two that begin together, the one written first.
        runs.Sort(static (a, b) => a.Start != b.Start ? a.Start.CompareTo(b.Start) : a.Written.CompareTo(b.Written));

        var holding = new List<Run>();   // the runs begun at or before pos that do not end before it
        int begun = 0;
        long pos = first;
        while (pos <= last)
        {
            RenamesSpanPart? best = null;
            int bestWritten = 0;
            holding.RemoveAll(run => run.End < pos);
            for (; begun < runs.Count && runs[begun].Start <= pos; begun++)
                if (runs[begun].End >= pos) holding.Add(runs[begun]);
            long next = begun < runs.Count ? Math.Min(last + 1, runs[begun].Start) : last + 1;   // where the nearest cell after pos begins
            foreach (var run in holding)
            {
                long k = (pos - run.Start) / run.Stride;                    // the occurrence that begins at or before pos, zero-based
                long cell = run.Start + k * run.Stride;
                if (pos >= cell + run.Cell)                                 // the pad after an aligned occurrence
                {
                    next = Math.Min(next, cell + run.Stride);
                    continue;
                }
                // the whole leaf (every occurrence) starting exactly here and fitting the window
                if (run.Start == pos && run.End <= last)
                    Consider(new RenamesSpanPart(run.Leaf, null, pos - first, 0, run.Bits, run.Outer), run.Written);
                int occurrence = (int)k + 1;
                if (cell == pos && cell + run.Cell - 1 <= last)             // a whole cell (or the whole 1-occurrence leaf)
                    Consider(new RenamesSpanPart(run.Leaf, run.Count == 1 ? null : occurrence, pos - first, 0, run.Cell, run.Outer), run.Written);
                else                                                        // a partial slice of the containing cell
                    Consider(new RenamesSpanPart(run.Leaf, occurrence, pos - first, pos - cell, Math.Min(last + 1, cell + run.Cell) - pos, run.Outer), run.Written);
            }
            if (best is { } chosen)
            {
                span.Add(chosen);
                pos += chosen.LengthBits;
                continue;
            }
            if (!HoldsBits || next > BitLayout.Characters(pos) * BitLayout.BitsPerCharacter) return false;
            pos = next;

            void Consider(RenamesSpanPart c, int written)
            {
                // prefer: whole (non-partial) over partial; then the longest cover; then the narrowest leaf; then the one written first
                if (best is { } b && Preference(b, bestWritten).CompareTo(Preference(c, written)) <= 0) return;
                (best, bestWritten) = (c, written);
            }

            static (bool Partial, long Uncovered, long Cell, int Written) Preference(RenamesSpanPart part, int written) =>
                (part.IsPartial, -part.LengthBits, RenamesSpanPart.CellBits(part.Leaf), written);
        }
        return span.Count > 0;

        void AddRuns(WrittenExtent of, int level, long delta, List<int> outer)
        {
            if (level == of.Tables.Length)
            {
                var run = new Run(of.Leaf, _offsets[of.Leaf] + delta, RenamesSpanPart.CellBits(of.Leaf), StrideOf(of.Leaf), RecordLayout.Occurrences(of.Leaf), [.. outer], of.Written);
                if (run.End >= first && run.Start <= last) runs.Add(run);
                return;
            }
            var table = of.Tables[level];
            long stride = StrideOf(table), start = _offsets[table] + delta;
            long from = first <= start ? 1 : (first - start) / stride + 1;
            long to = last < start ? 0 : Math.Min(table.Occurs!.Value, (last - start) / stride + 1);
            for (long k = from; k <= to; k++)
            {
                outer.Add((int)k);
                AddRuns(of, level + 1, delta + (k - 1) * stride, outer);
                outer.RemoveAt(outer.Count - 1);
            }
        }
    }

    /// <summary>The leaves whose storage, with every occurrence, reaches the bits <paramref name="first"/> to <paramref name="last"/>: from the leaves in the order they
    /// begin, those that begin by <paramref name="last"/>, a half of them passed over where none beneath it ends at <paramref name="first"/> or after.</summary>
    private List<WrittenExtent> ExtentsIn(long first, long last)
    {
        var extents = _extents ??= Extents();
        var reached = new List<WrittenExtent>();
        if (extents.Length > 0) Find(1, 0, extents.Length - 1);
        return reached;

        void Find(int node, int low, int high)
        {
            if (_furthest[node] < first || extents[low].Start > last) return;
            if (low == high) { reached.Add(extents[low]); return; }
            int middle = (low + high) / 2;
            Find(2 * node, low, middle);
            Find(2 * node + 1, middle + 1, high);
        }

        WrittenExtent[] Extents()
        {
            var written = new List<WrittenExtent>();
            Walk(_owner, []);
            var ordered = written.OrderBy(static e => e.Start).ToArray();
            if (ordered.Length == 0) return ordered;
            _furthest = new long[4 * ordered.Length];
            Furthest(1, 0, ordered.Length - 1);
            return ordered;

            void Walk(DataItem n, List<DataItem> tables)
            {
                if (n.IsElementary)
                {
                    if (RecordLayout.OccupiedBits(n) <= 0) return;
                    long end = RecordLayout.Plus(_offsets[n], RecordLayout.OccupiedBits(n)) - 1;
                    foreach (var table in tables) end = RecordLayout.Plus(end, RecordLayout.Product(StrideOf(table), table.Occurs!.Value - 1));
                    written.Add(new WrittenExtent(n, [.. tables], _offsets[n], end, written.Count));
                    return;
                }
                if (n.IsDynamicTable) return;
                bool isTable = n.Occurs is not null;
                if (isTable) tables.Add(n);
                foreach (var c in n.Children) Walk(c, tables);
                if (isTable) tables.RemoveAt(tables.Count - 1);
            }

            long Furthest(int node, int low, int high) => _furthest[node] = low == high ? ordered[low].End
                : Math.Max(Furthest(2 * node, low, (low + high) / 2), Furthest(2 * node + 1, (low + high) / 2 + 1, high));
        }
    }
}
