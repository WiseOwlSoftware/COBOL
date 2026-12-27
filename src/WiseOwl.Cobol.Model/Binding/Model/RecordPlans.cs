// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One step of a record description entry's <see cref="RecordPlanModel"/>: a window of its byte image and what the item
/// there is, the compile-time twin of the runtime's <c>RecordStep</c>, from which the emitter renders it.</summary>
/// <param name="Kind">What the window is (<see cref="RecordStepKind"/>).</param>
/// <param name="Offset">The first byte of the window in the record's image.</param>
/// <param name="Length">The bytes of the window.</param>
/// <param name="Pic">The numeric item's picture and usage, the profile the runtime decodes it by, for the kinds that carry a value.</param>
/// <param name="Bits">For a bit run, the absolute start bit and the bit count of each item, two integers for each.</param>
/// <param name="VariableItems">For a bit run, how many items at its end are in an OCCURS DEPENDING ON table.</param>
internal sealed record PlanStep(RecordStepKind Kind, int Offset, int Length, PicInfo? Pic = null, int[]? Bits = null, int VariableItems = 0);

/// <summary>An item whose size the program decides as it runs, the compile-time twin of the runtime's <c>RecordPart</c>.</summary>
/// <param name="FixedAt">The byte it stands at in the entry's image with every such item empty, the layout <see cref="RecordLayout"/> gives an entry that holds one.</param>
/// <param name="Kind">What a dynamic-length item is on the medium.</param>
/// <param name="LayoutCode">Its unit and DYNAMIC LENGTH STRUCTURE (<see cref="RecordLayout.LayoutCodeOf"/>).</param>
/// <param name="MaxSize">The most characters of a dynamic-length item, the most occurrences of a dynamic-capacity table.</param>
/// <param name="Element">The plan of one occurrence of a dynamic-capacity table; null for a dynamic-length item.</param>
internal sealed record PlanPart(int FixedAt, RecordStepKind Kind, int LayoutCode, int MaxSize, RecordPlanModel? Element = null);

/// <summary>A record description entry as the steps of its byte image (<see cref="RecordPlans.Of"/>). <paramref name="WholeItem"/> is true for the entry that is one elementary
/// character item of run-time length (<see cref="RecordPlans.IsWholeItem"/>): its one step stretches over the whole image of the record, whatever its length.</summary>
internal sealed record RecordPlanModel(int Width, IReadOnlyList<PlanStep> Steps, bool WholeItem = false)
{
    /// <summary>The items whose size varies, in the order of the record; the steps are those of the image with every one of them empty.</summary>
    public IReadOnlyList<PlanPart> Parts { get; init; } = [];

    /// <summary>For an entry with <see cref="Parts"/>, the byte its OCCURS DEPENDING ON table starts in, or −1 when it has none.</summary>
    public int TableAt { get; init; } = -1;

    /// <summary>The parts each occurrence of that table holds.</summary>
    public int TableParts { get; init; }

    /// <summary>How many items of the entry vary in size: its <see cref="Parts"/>, and an OCCURS DEPENDING ON table whose occurrences hold none, for the entry has a part.</summary>
    public int VaryingItems => Parts.Count + (TableAt >= 0 && TableParts == 0 ? 1 : 0);

    /// <summary>Whether the characters of a record do not say where each of those items ends: one that is not laid out by a DYNAMIC LENGTH STRUCTURE, which says its own length
    /// (§2023:12.3.7.4 GR18, GR19), has another after it.</summary>
    public bool PartsNeedStatedSizes =>
        Parts.Take(VaryingItems - 1).Any(p => CobolDynStructure.FromCode(p.LayoutCode) is null);
}

/// <summary>
/// The one layout of a record description entry as formattable items, the elementary data description entries of the entry
/// (ISO §2023:13.18.24.4 GR3: "Elementary data description entries of the selected record description entry are used to determine
/// the data items to be formatted"; §2023:13.18.13.4 GR4: "each data item described with usage display in the selected record
/// description entry") as the contiguous, non-overlapping steps of its byte image that the runtime's
/// <see cref="RecordFormat"/> translates. Which kind of item selects which step is the FORMAT clause's (GR4 - GR6) and the
/// runtime's; this walk only says what each item is, and where it is.
/// <para><b>Occurrences.</b> A table's every occurrence is a step of its own (GR3 reads the elementary entries; each occurrence is
/// a data item, §2023:8.5.1.8), at the first occurrence's offset plus the occurrence stride. The occurrences of a table whose size depends
/// on a data item (OCCURS DEPENDING ON, §2002:13.16.36) are planned at the table's maximum: the table is the last storage of the entry (§2023:13.18.38.3 SR22), so the size of a record
/// says which of them it holds, and nothing reads the data item.</para>
/// <para><b>Items whose size varies.</b> A dynamic-length item and a dynamic-capacity table (§2023:8.5.1.10, §2023:8.5.1.9) have no window in the entry's image: each is a
/// <see cref="PlanPart"/> at its place among the other items, which the runtime gives its window in each record.</para>
/// <para><b>Overlap.</b> Under FORMAT no item redefines another (SR2), so no two items overlap. A SELECT WHEN record under a CODE-SET
/// clause may redefine; its bytes are converted once, as the item that comes first in memory order and then in the order written.</para>
/// </summary>
internal static class RecordPlans
{
    /// <summary>Whether every elementary item of the entry is described with usage display, so that an alphabet converting "each data item described with
    /// usage display" (§2023:13.18.13.4 GR4) converts the record whole.</summary>
    public static bool HoldsOnlyDisplayItems(DataItem entry) =>
        RecordTree.SelfAndDescendantsOf(entry).Where(d => d.IsElementary).All(d => KindOf(d) is RecordStepKind.Display or RecordStepKind.Zoned);

    /// <summary>Whether the entry is one elementary item whose length is decided at run time: a dynamic-length item (§2023:13.18.19), or
    /// the unique data item reference modification creates (§2023:8.4.3.3.4 GR5, GR6, held as one: <c>SequentialIoBinder.FormatEntryOf</c>). It has no items but itself.
    /// FORMAT CHARACTER selects it for formatting (§2023:13.18.24.4 GR4: class alphabetic, alphanumeric, national and boolean of usage display), and the
    /// representation this implementation gives such an item (GR10) is the item itself, an alphanumeric item's characters converted by the alphanumeric
    /// CODE-SET alphabet and a national item's byte pairs (<c>RecordStepKind.Display</c>, <c>RecordStepKind.Raw</c>), the same translation for every one of its
    /// characters wherever it falls. So its plan is one step over the record's whole image, the length of the record. The slice of a usage bit item that a READ INTO
    /// names with positions known at run time is one too: BIT formats each of its bits (GR5), and the record on the medium says how many there are.</summary>
    public static bool IsWholeItem(DataItem entry) =>
        entry is { IsElementary: true, IsDynamicLength: true } && WholeKindOf(entry) is RecordStepKind.Display or RecordStepKind.Raw or RecordStepKind.BitRun;

    private static RecordStepKind WholeKindOf(DataItem entry) => entry.Pic is { Usage: Usage.Bit } ? RecordStepKind.BitRun : KindOf(entry);

    /// <summary>The plan of one description entry, whose image is <see cref="RecordLayout.PhysicalWidth"/> bytes: a record description entry, or, for a file with no
    /// record description entry (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2c), the data description entry of a READ INTO or WRITE FROM identifier, which may be any item
    /// of its record: the offsets are the entry's own.</summary>
    public static RecordPlanModel Of(DataItem record) =>
        IsWholeItem(record) ? new RecordPlanModel(0, [new PlanStep(WholeKindOf(record), 0, 0, record.Pic)], WholeItem: true) : new Walk(record).Plan();

    /// <summary>The walk of one entry: what <see cref="Of"/> answers, collected item by item.</summary>
    private sealed class Walk(DataItem record)
    {
        private readonly record struct Window(long StartBit, long Bits, DataItem Leaf, bool Variable);

        private readonly RecordOffsets _offsets = new(record);
        private readonly List<Window> _windows = [];
        private readonly List<PlanPart> _parts = [];
        private readonly HashSet<int> _partPlaces = [];
        /// <summary>The bits <see cref="RecordLayout"/> reserves for the element of each dynamic-capacity table, which the image with the table empty does not have.</summary>
        private readonly List<(long Start, long Bits)> _reserved = [];
        private int _tableAt = -1;
        private int _tableParts;

        public RecordPlanModel Plan()
        {
            CollectOne(record, 0, variable: false);
            if (_reserved.Count > 0)
            {
                for (int i = 0; i < _windows.Count; i++) _windows[i] = _windows[i] with { StartBit = Unreserved(_windows[i].StartBit) };
                for (int i = 0; i < _parts.Count; i++) _parts[i] = _parts[i] with { FixedAt = Unreserved(_parts[i].FixedAt) };
                if (_tableAt >= 0) _tableAt = Unreserved(_tableAt);
            }
            foreach (var part in _parts) _partPlaces.Add(part.FixedAt);
            // Memory order, then the order written (a stable sort over the depth-first walk).
            var ordered = _windows.Select((w, i) => (w, i)).OrderBy(p => p.w.StartBit).ThenBy(p => p.i).Select(p => p.w).ToList();

            int width = Unreserved(RecordLayout.PhysicalWidth(record));
            var steps = new List<PlanStep>();
            int at = 0;   // the first byte no step covers
            for (int i = 0; i < ordered.Count; i++)
            {
                var (startBit, bits, leaf, variable) = ordered[i];
                int first = RecordLayout.ItemSize(startBit / 8);
                if (first < at) continue;   // overlaps an item already placed: its bytes are converted once
                if (BitLayout.IsBitLeaf(leaf))
                {
                    // A run: every following bit item that starts in a byte the run already reaches.
                    var run = new List<int> { RecordLayout.ItemSize(startBit), RecordLayout.ItemSize(bits) };
                    int variables = variable ? 1 : 0;
                    int end = RecordLayout.ItemSize((startBit + bits - 1) / 8);
                    while (i + 1 < ordered.Count && BitLayout.IsBitLeaf(ordered[i + 1].Leaf) && ordered[i + 1].StartBit / 8 <= end)
                    {
                        i++;
                        run.Add(RecordLayout.ItemSize(ordered[i].StartBit));
                        run.Add(RecordLayout.ItemSize(ordered[i].Bits));
                        if (ordered[i].Variable) variables++;
                        end = Math.Max(end, RecordLayout.ItemSize((ordered[i].StartBit + ordered[i].Bits - 1) / 8));
                    }
                    AddRaw(steps, at, first);
                    steps.Add(new PlanStep(RecordStepKind.BitRun, first, end - first + 1, Bits: [.. run], VariableItems: variables));
                    at = end + 1;
                    continue;
                }
                int length = leaf.ByteWidth;
                if (length <= 0) continue;
                AddRaw(steps, at, first);
                steps.Add(new PlanStep(KindOf(leaf), first, length, leaf.Pic));
                at = first + length;
            }
            AddRaw(steps, at, width);
            return new RecordPlanModel(width, Merge(steps)) { Parts = _parts, TableAt = _parts.Count > 0 ? _tableAt : -1, TableParts = _tableParts };
        }

        private long Unreserved(long bit) => bit - _reserved.Where(r => r.Start < bit).Sum(r => r.Bits);

        private int Unreserved(int at) => RecordLayout.ItemSize(Unreserved((long)at * BitLayout.BitsPerCharacter) / BitLayout.BitsPerCharacter);

        /// <summary>The bytes from <paramref name="from"/> to <paramref name="to"/>, which no item has: one raw window, or two where a part stands among them.</summary>
        private void AddRaw(List<PlanStep> steps, int from, int to)
        {
            foreach (int place in _partPlaces.Where(p => p > from && p < to).Order().Append(to))
            {
                if (place > from) steps.Add(new PlanStep(RecordStepKind.Raw, from, place - from));
                from = place;
            }
        }

        /// <summary>Adjacent raw steps with no part between them are one raw window.</summary>
        private List<PlanStep> Merge(List<PlanStep> steps)
        {
            var merged = new List<PlanStep>();
            foreach (var step in steps)
                if (step.Kind is RecordStepKind.Raw && merged.Count > 0 && merged[^1].Kind is RecordStepKind.Raw && !_partPlaces.Contains(step.Offset))
                    merged[^1] = merged[^1] with { Length = merged[^1].Length + step.Length };
                else merged.Add(step);
            return merged;
        }

        /// <summary>The elementary items beneath <paramref name="item"/>, with the bit each starts at in the record: every occurrence of a table.</summary>
        private void Collect(DataItem item, long bitDelta, bool variable)
        {
            if (item.IsDynamicTable)
            {
                _parts.Add(new PlanPart(ByteOf(item, bitDelta), RecordStepKind.Raw, RecordLayout.LayoutCodeOf(item), item.VariableComponentMax, new Walk(item).Plan()));
                _reserved.Add(((long)_parts[^1].FixedAt * BitLayout.BitsPerCharacter, (long)RecordLayout.PhysicalOccurrenceWidth(item) * BitLayout.BitsPerCharacter));
                return;
            }
            if (item.Occurs is not { } occurs) { CollectOne(item, bitDelta, variable); return; }
            long stride = item.HasBitDescendant ? BitLayout.StrideBits(item) : RecordLayout.Product(RecordLayout.PhysicalOccurrenceWidth(item), BitLayout.BitsPerCharacter);
            bool depending = item.OccursSpec is { DependingOperand: not null };
            int before = _parts.Count;
            for (int k = 0; k < occurs; k++)
            {
                CollectOne(item, RecordLayout.Plus(bitDelta, RecordLayout.Product(k, stride)), variable || depending);
                if (depending && k == 0) (_tableAt, _tableParts) = (ByteOf(item, bitDelta), _parts.Count - before);
            }
        }

        private void CollectOne(DataItem item, long bitDelta, bool variable)
        {
            if (!item.IsElementary)
            {
                foreach (var child in item.Children) Collect(child, bitDelta, variable);
                return;
            }
            if (item.IsDynamicLength)
            {
                _parts.Add(new PlanPart(ByteOf(item, bitDelta), KindOf(item), RecordLayout.LayoutCodeOf(item), item.SlotMaxSize));
                return;
            }
            bool bit = BitLayout.IsBitLeaf(item);
            if (StartBit(item, bit) is not { } start) return;   // a bit item the layout walk cannot place (reported where the layout is)
            // Both walks answer the first occurrence's place, so a table's later occurrences are all in the delta.
            _windows.Add(new(RecordLayout.Plus(start, bitDelta), bit ? item.Pic!.Length : RecordLayout.Product(item.ByteWidth, BitLayout.BitsPerCharacter), item, variable));
        }

        private int ByteOf(DataItem item, long bitDelta) => RecordLayout.ItemSize(RecordLayout.Plus(StartBit(item, inBits: false) ?? 0, bitDelta) / BitLayout.BitsPerCharacter);

        /// <summary>The bit <paramref name="item"/>'s first occurrence starts at in the entry. A record holding usage bit items is laid out by the bit walk (§2023:8.5.1.6.3), which places
        /// every item of it, the characters after a run of bits included; any other record by the byte walk (an overlay the bit walk cannot place falls back to it). Null for a bit
        /// item (<paramref name="inBits"/>) the bit walk cannot place.</summary>
        private long? StartBit(DataItem item, bool inBits)
        {
            long start = record.HasBitDescendant ? BitLayout.StartBitOf(record, item) : -1;
            return start >= 0 ? start : inBits ? null : RecordLayout.Product(_offsets.OffsetInEntry(item) ?? 0, BitLayout.BitsPerCharacter);
        }
    }

    /// <summary>What the runtime does with an elementary item: how it is formatted when a FORMAT kind selects it, and which
    /// alphabet converts it (§2023:13.18.24.4 GR4 - GR6; §2023:13.18.13.4 GR4).</summary>
    private static RecordStepKind KindOf(DataItem leaf)
    {
        if (leaf.Pic is not { } pic) return RecordStepKind.Raw;
        return pic.Category switch
        {
            // Class alphabetic and alphanumeric, numeric-edited (class alphanumeric): characters of usage display.
            PicCategory.Alphanumeric or PicCategory.NumericEdited => pic.Usage is Usage.Display ? RecordStepKind.Display : RecordStepKind.Raw,
            PicCategory.Boolean => pic.Usage is Usage.Display ? RecordStepKind.Display : RecordStepKind.Raw,
            PicCategory.Numeric => pic.Usage switch
            {
                Usage.Display => RecordStepKind.Zoned,
                Usage.National => RecordStepKind.NationalNumeric,
                Usage.Float or Usage.Double or Usage.FloatShort or Usage.FloatLong or Usage.FloatExtended
                    or Usage.FloatBinary32 or Usage.FloatBinary64 => RecordStepKind.Float,
                _ => pic.ByteForm is NumericByteForm.None ? RecordStepKind.Raw : RecordStepKind.Numeric,
            },
            // A national item crosses the medium as its byte pairs: no alphabet of this implementation converts them.
            _ => RecordStepKind.Raw,
        };
    }
}
