// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The storage window of a level-66 <c>RENAMES data-name-2 THROUGH data-name-3</c> entry and the record's parts that tile it.
/// The alias is the record's STORAGE WINDOW from data-name-2's first byte to data-name-3's last
/// (§2023:13.18.45.4 GR2: "an alphanumeric group item" over the record's storage), so it reads and writes as one elementary
/// alphanumeric item of the window's width.
/// <para>⛔ EVERY OFFSET IS THE RECORD'S ONE OFFSET WALK (<see cref="RecordLayout.OffsetsInRootWithEveryIndexOne"/>): the window and its parts are measured on the basis the storage is laid out on, a redefiner at its target's offset
/// (§2023:13.18.44.4 GR1). The tiler keeps no walk of its own summing the earlier siblings' bytes: that would be a second statement of the
/// layout that the next layout rule would have to remember. Widths are the items' storage bytes
/// (<see cref="RecordLayout.OccupiedBytes"/>; a national position is two, D-N1).</para>
/// </summary>
internal sealed class RenamesWindowTiler
{
    private readonly DataItem _owner;
    private readonly IReadOnlyDictionary<DataItem, int> _offsets;

    /// <summary>A tiler over the record <paramref name="owner"/> belongs to: <paramref name="owner"/> is the record whose level-66
    /// entries are tiled, or the group a TYPEDEF's RENAMES was cloned onto (§2023:13.18.58.4 GR1). Offsets are measured from the
    /// record's own root either way; the parts are taken from <paramref name="owner"/>'s subtree.</summary>
    public RenamesWindowTiler(DataItem owner)
    {
        _owner = owner;
        var record = owner.Root;
        _offsets = RecordLayout.OffsetsInRootWithEveryIndexOne(record);
    }

    /// <summary>The offset in its record of <paramref name="item"/>'s every-subscript-1 occurrence.</summary>
    public int Offset(DataItem item) => _offsets[item];

    /// <summary>The storage bytes every occurrence of <paramref name="item"/> occupies.</summary>
    private static int Width(DataItem item) => RecordLayout.OccupiedBytes(item);

    /// <summary>The first byte of the window: data-name-2's first byte.</summary>
    public int WindowStart(DataItem from) => Offset(from);

    /// <summary>The last byte of the window: data-name-3's last byte.</summary>
    public int WindowEnd(DataItem thru) => Offset(thru) + Width(thru) - 1;

    /// <summary>The storage area <paramref name="item"/> describes, first and last unit, in BITS for a record that holds a bit item
    /// (§2023:8.5.1.6.3 packs same-level bit items into shared bytes; <see cref="BitLayout"/>) and in bytes otherwise: the extents
    /// §2023:13.18.45.3 SR11 compares.</summary>
    public (long Start, long End) ExtentOf(DataItem item)
    {
        if (_owner.HasBitDescendant && BitLayout.StartBitOf(_owner, item) is var bitStart and >= 0)
            return (bitStart, bitStart + BitLayout.RunBits(item) - 1);
        int at = Offset(item);
        return (at, at + Width(item) - 1);
    }

    /// <summary>Tiles the window [<paramref name="startOff"/>, <paramref name="endOff"/>] with the owner's leaves into
    /// <paramref name="span"/>, in storage order; false when some byte of it is covered by no leaf.
    /// <para>Every leaf of the owner with its storage extent is a candidate, REDEFINES views INCLUDED: a view reads the storage it
    /// overlays exactly as the redefined entry does (NC252A's <c>RDF8-5 THRU RDF8-6</c> lies inside a double redefinition of an
    /// OCCURS 36 table, and only those two views tile that window). Views are never counted twice because the tiling advances by
    /// what it covered.</para>
    /// <para>⛔ A LEAF UNDER AN OCCURS GROUP LIVES ONCE PER OCCURRENCE OF THAT GROUP. §2023:13.18.45.3 SR3 bars an
    /// OCCURS only on the three NAMED operands, so a table may lie INSIDE the window, and its elementary items repeat at the
    /// GROUP's stride: S4 of <c>05 ST OCCURS 2. 10 S4 PIC X.</c> is two cells, one per ST. The walk carries the enclosing table
    /// groups, and each leaf contributes one RUN per combination of their occurrences that the window reaches (a run = the leaf's
    /// own contiguous occurrences within one outer occurrence); only the occurrences the window intersects are visited, so a large
    /// table elsewhere in the record costs nothing. A table whose extent is not fixed (dynamic-capacity) lies outside every legal
    /// window (§2023:13.18.45.3 SR8) and is not entered.</para>
    /// <para>GREEDY TILING: at each position take the LONGEST whole leaf (or whole table cell) that starts exactly there and fits
    /// inside the window; else the most specific (narrowest) leaf cell containing the position, as a partial slice up to the
    /// window's end or the cell's end. ⛔ EVERY CANDIDATE IS ADDRESSABLE, because a part is a range of STORAGE BYTES
    /// (<see cref="RenamesSpanPart"/>): a slice whose boundary falls on the odd byte of a national
    /// character, and an interior byte only half a national character covers (an alphanumeric REDEFINES view shorter than the
    /// national item it redefines), are bytes of the record's storage like any other, and the alias is "an alphanumeric group
    /// item" over that storage (§2023:13.18.45.4 GR2).</para></summary>
    public bool Tile(int startOff, int endOff, List<RenamesSpanPart> span)
    {
        var leaves = new List<(DataItem Leaf, int Off, int W, int Occ, int[] Outer)>();
        Walk(_owner, []);

        int pos = startOff;
        while (pos <= endOff)
        {
            RenamesSpanPart? best = null;
            foreach (var (leaf, off, w, occ, outer) in leaves)
            {
                int total = RecordLayout.ItemSize(RecordLayout.Product(w, occ));
                if (pos < off || pos > off + total - 1) continue;          // the leaf does not contain pos
                // the whole leaf (every occurrence) starting exactly here and fitting the window
                if (off == pos && off + total - 1 <= endOff)
                    Consider(new RenamesSpanPart(leaf, null, 1, total, outer));
                int k = (pos - off) / w + 1;                                // the occurrence containing pos
                int cellLo = RecordLayout.OccurrenceAt(off, k - 1, w), cellHi = cellLo + w - 1;
                if (cellLo == pos && cellHi <= endOff)                      // a whole cell (or the whole 1-occurrence leaf)
                    Consider(new RenamesSpanPart(leaf, occ == 1 ? null : k, 1, w, outer));
                else                                                        // a partial slice of the containing cell
                    Consider(new RenamesSpanPart(leaf, k, pos - cellLo + 1, Math.Min(endOff, cellHi) - pos + 1, outer));
            }
            if (best is not { LengthBytes: > 0 } chosen) return false;
            span.Add(chosen);
            pos += chosen.LengthBytes;

            void Consider(RenamesSpanPart c)
            {
                // prefer: whole (non-partial) over partial; then the longest cover; then the narrowest leaf
                if (best is not { } b
                    || (b.IsPartial && !c.IsPartial)
                    || (b.IsPartial == c.IsPartial && c.LengthBytes > b.LengthBytes)
                    || (b.IsPartial == c.IsPartial && c.LengthBytes == b.LengthBytes && c.Leaf.ByteWidth < b.Leaf.ByteWidth))
                    best = c;
            }
        }
        return span.Count > 0;

        void Walk(DataItem n, List<DataItem> tables)
        {
            if (n.IsElementary) { if (Width(n) > 0) AddRuns(n, tables, 0, 0, []); return; }
            if (n.IsDynamicTable) return;
            bool isTable = n.Occurs is not null;
            if (isTable) tables.Add(n);
            foreach (var c in n.Children) Walk(c, tables);
            if (isTable) tables.RemoveAt(tables.Count - 1);
        }

        void AddRuns(DataItem leaf, List<DataItem> tables, int level, int delta, List<int> outer)
        {
            if (level == tables.Count)
            {
                int off = Offset(leaf) + delta, total = Width(leaf);
                if (off + total - 1 >= startOff && off <= endOff)
                    // Occurrences of a bit item that share bytes (§2023:8.5.1.6.3) are no run of byte cells: the table is one cell.
                    leaves.Add(BitLayout.OccurrencesShareBytes(leaf) ? (leaf, off, total, 1, [.. outer])
                        : (leaf, off, leaf.ByteWidth, RecordLayout.Occurrences(leaf), [.. outer]));
                return;
            }
            var table = tables[level];
            int stride = table.ByteWidth, groupOff = Offset(table) + delta;
            int first = startOff <= groupOff ? 1 : (startOff - groupOff) / stride + 1;
            int last = endOff < groupOff ? 0 : Math.Min(table.Occurs!.Value, (endOff - groupOff) / stride + 1);
            for (int k = first; k <= last; k++)
            {
                outer.Add(k);
                AddRuns(leaf, tables, level + 1, RecordLayout.OccurrenceAt(delta, k - 1, stride), outer);
                outer.RemoveAt(outer.Count - 1);
            }
        }
    }
}
