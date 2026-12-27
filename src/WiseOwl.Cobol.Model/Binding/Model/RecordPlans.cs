// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One step of a record description entry's <see cref="RecordPlanModel"/>: a window of its byte image and what the item
/// there is, the compile-time twin of the runtime's <c>RecordStep</c>, from which the emitter renders it.</summary>
/// <param name="Kind">What the window is (<see cref="RecordStepKind"/>).</param>
/// <param name="Offset">The first byte of the window in the record's image.</param>
/// <param name="Length">The bytes of the window.</param>
/// <param name="Pic">The numeric item's picture and usage, the profile the runtime decodes it by, for the kinds that carry a value.</param>
/// <param name="Bits">For a bit run, the absolute start bit and the bit count of each item, two integers for each.</param>
/// <param name="Guard">For a step in an occurrence of an OCCURS DEPENDING ON table, the condition that the record has that occurrence.</param>
internal sealed record PlanStep(RecordStepKind Kind, int Offset, int Length, PicInfo? Pic = null, int[]? Bits = null, PlanGuard? Guard = null);

/// <summary>The condition that a record has occurrence <paramref name="Occurrence"/> of an OCCURS DEPENDING ON table: the value of the
/// data item at <paramref name="CountOffset"/> (<paramref name="CountLength"/> bytes of the record's image, described by
/// <paramref name="CountPic"/>) reaches it, the value held within the table's <paramref name="Min"/> and <paramref name="Max"/>. For a data item in a table whose subscripts are read at run
/// time (<see cref="RecordPlanModel.CountDisplacement"/>) <paramref name="CountOffset"/> is that of its first occurrence.</summary>
internal sealed record PlanGuard(int CountOffset, int CountLength, PicInfo? CountPic, int Min, int Max, int Occurrence);

/// <summary>A record description entry as the steps of its byte image (<see cref="RecordPlans.Of"/>); <paramref name="OutsideCount"/> is the OCCURS clause
/// of a table of the entry whose DEPENDING ON data item is outside the entry, or null. <paramref name="CountDisplacement"/> is, for a DEPENDING ON data item of the entry that is
/// an occurrence of a table its subscripts name at run time (§2002:13.16.36.2 SR2 admits them), the bytes from its first occurrence to that one, or null. <paramref name="WholeItem"/> is true for the entry that is one elementary
/// character item of run-time length (<see cref="RecordPlans.IsWholeItem"/>): its one step stretches over the whole image of the record, whatever its length.</summary>
internal sealed record RecordPlanModel(int Width, IReadOnlyList<PlanStep> Steps, OccursSpec? OutsideCount = null, Position? CountDisplacement = null, bool WholeItem = false);

/// <summary>
/// The one layout of a record description entry as formattable items, the elementary data description entries of the entry
/// (ISO §2023:13.18.24.4 GR3: "Elementary data description entries of the selected record description entry are used to determine
/// the data items to be formatted"; §2023:13.18.13.4 GR4: "each data item described with usage display in the selected record
/// description entry") as the contiguous, non-overlapping steps of its byte image that the runtime's
/// <see cref="RecordFormat"/> translates. Which kind of item selects which step is the FORMAT clause's (GR4 - GR6) and the
/// runtime's; this walk only says what each item is, and where it is.
/// <para><b>Occurrences.</b> A table's every occurrence is a step of its own (GR3 reads the elementary entries; each occurrence is
/// a data item, §2023:8.5.1.8), at the first occurrence's offset plus the occurrence stride. The occurrences of a table whose size depends
/// on a data item (OCCURS DEPENDING ON, §2002:13.16.36) are planned at the table's maximum, each step guarded by the occurrence it is in
/// (<see cref="PlanGuard"/>): the record on the medium holds the occurrences the data item's value reaches, and the runtime asks the guard of
/// the record it translates. A record whose layout has no such plan, a dynamic table or a dynamic-length item or an OCCURS DEPENDING ON table
/// the guard cannot be asked of, is what <see cref="UnplannableReason"/> names and the binder refuses.</para>
/// <para><b>Overlap.</b> Under FORMAT no item redefines another (SR2), so no two items overlap. A SELECT WHEN record under a CODE-SET
/// clause may redefine; its bytes are converted once, as the item that comes first in memory order and then in the order written.</para>
/// </summary>
internal static class RecordPlans
{
    /// <summary>Why the entry has no plan, or null when it has one: it holds a dynamic-length item or a dynamic-capacity table (§2023:8.5.1.9,
    /// §2023:8.5.1.10, their image has no fixed layout), or a table whose size depends on a data item (OCCURS DEPENDING ON) that the plan's
    /// guard cannot be asked of. The guard reads the data item from the record's image, at a place it has before the table's, and the
    /// table's occurrences are then the steps of one level: the data item lies in the same entry, in front of the table, of a
    /// usage the runtime reads a value from, and may be an occurrence of a table there (COBOL-2002, §2002:13.16.36.2 SR2); the table lies outside every other table, holds no other OCCURS DEPENDING ON table and no usage bit item.</summary>
    public static string? UnplannableReason(DataItem record, FileModel file)
    {
        if (IsWholeItem(record)) return null;
        if (UnplaceableReason(record) is { } unplaceable) return unplaceable;
        foreach (var table in RecordTree.SelfAndDescendantsOf(record).Where(d => d.OccursSpec is { DependingOperand: not null }))
            if (OdoRefusal(record, table, file) is { } why) return why;
        return null;
    }

    /// <summary>Why the entry's items have no fixed place in its image, or null when they have: the one shape a conversion that changes no width cannot be planned over
    /// (<see cref="FileModel.ConvertsByStatementOperand"/>). An OCCURS DEPENDING ON table keeps the places of its maximum, so it is no reason.</summary>
    public static string? UnplaceableReason(DataItem record) =>
        !IsWholeItem(record) && (RecordLayout.IsVariableLengthRecord(record)
            || RecordTree.SelfAndDescendantsOf(record).Any(d => d.OccursSpec is { IsDynamic: true } || d.IsDynamicTable))
            ? "holds an item whose length or number of occurrences varies as the program runs, so its items have no fixed place in the record" : null;

    /// <summary>Whether every elementary item of the entry is described with usage display, so that an alphabet converting "each data item described with
    /// usage display" (§2023:13.18.13.4 GR4) converts the record whole.</summary>
    public static bool HoldsOnlyDisplayItems(DataItem entry) =>
        RecordTree.SelfAndDescendantsOf(entry).Where(d => d.IsElementary).All(d => KindOf(d) is RecordStepKind.Display or RecordStepKind.Zoned);

    /// <summary>Whether the entry is one elementary item of usage display or national whose length is decided at run time: a dynamic-length item (§2023:13.18.19), or
    /// the unique data item reference modification creates (§2023:8.4.3.3.4 GR5, GR6, held as one: <c>SequentialIoBinder.FormatEntryOf</c>). It has no items but itself.
    /// FORMAT CHARACTER selects it for formatting (§2023:13.18.24.4 GR4: class alphabetic, alphanumeric, national and boolean of usage display), and the
    /// representation this implementation gives such an item (GR10) is the item itself, an alphanumeric item's characters converted by the alphanumeric
    /// CODE-SET alphabet and a national item's byte pairs (<c>RecordStepKind.Display</c>, <c>RecordStepKind.Raw</c>), the same translation for every one of its
    /// characters wherever it falls. So its plan is one step over the record's whole image, the length of the record. A usage bit item is no such item: BIT
    /// formats each of its bits (GR5).</summary>
    public static bool IsWholeItem(DataItem entry) =>
        entry is { IsElementary: true, IsDynamicLength: true, Pic.Usage: not Usage.Bit } && KindOf(entry) is RecordStepKind.Display or RecordStepKind.Raw;

    private static string? OdoRefusal(DataItem record, DataItem table, FileModel file)
    {
        string name = table.DisplayName;
        if (table.Parent is { } parent && InTable(parent))
            return $"holds the OCCURS DEPENDING ON table '{name}' within another table, so its occurrences have no one place in the record";
        if (RecordTree.DescendantsOf(table).Any(d => d.OccursSpec is { DependingOperand: not null }))
            return $"holds the OCCURS DEPENDING ON table '{name}', which holds another OCCURS DEPENDING ON table";
        if (table.HasBitDescendant)
            return $"holds the OCCURS DEPENDING ON table '{name}', which holds items of usage bit";
        if (table.OccursSpec!.Depending is not { } count)
            return $"holds the OCCURS DEPENDING ON table '{name}', whose DEPENDING ON data item is not a data item the table can depend on";
        string countName = count.DisplayName;
        if (!Within(count, record))
            return OutsideCountRefusal(table, count, file);
        if (KindOf(count) is not (RecordStepKind.Zoned or RecordStepKind.NationalNumeric or RecordStepKind.Numeric))
            return $"holds the OCCURS DEPENDING ON table '{name}', whose DEPENDING ON data item '{countName}' has a usage the record's translation reads no value from";
        if (RecordLayout.OffsetInRootWithEveryIndexOne(count) is not { } countAt || RecordLayout.OffsetInRootWithEveryIndexOne(table) is not { } tableAt
            || RecordLayout.Plus(countAt, LastOccurrenceDisplacement(count)) + count.ByteWidth > tableAt)
            return $"holds the OCCURS DEPENDING ON table '{name}', and its DEPENDING ON data item '{countName}' does not come before the table, so a record read from the medium has no count of occurrences to be read by";
        return null;
    }

    /// <summary>A DEPENDING ON data item outside the record description entry is the table's count to a WRITE, which reads the data item itself; it has
    /// to be one the program's registration can read: a working-storage item, outside every record of the file (the file's own areas hold the
    /// record being translated).</summary>
    private static string? OutsideCountRefusal(DataItem table, DataItem count, FileModel file)
    {
        var root = count.Root;
        if (root.Section is not EntrySection.WorkingStorage || file.Records.Any(r => ReferenceEquals(r, root)))
            return $"holds the OCCURS DEPENDING ON table '{table.DisplayName}', whose DEPENDING ON data item '{count.DisplayName}' is outside the record "
                + "description entry and not in the working-storage section, so a record translated at the file's registration has no way to read it";
        return null;
    }

    /// <summary>The bytes from the first occurrence of <paramref name="item"/> to its last: zero for an item in no table.</summary>
    private static int LastOccurrenceDisplacement(DataItem item) =>
        RecordLayout.OccurrenceDisplacement(item, [.. item.SubscriptLevels().Select(level => level.Occurs ?? 1)]);

    /// <summary>The displacement <see cref="RecordPlanModel.CountDisplacement"/> states for the DEPENDING ON data item of <paramref name="table"/>: the position arithmetic
    /// of its subscripts over the occurrence widths (<see cref="RecordLayout.OccurrenceDisplacement"/>'s law), each tested against its table's number of
    /// occurrences (§2002:8.4.1.2.3 GR2). Null when the subscripts are constants, whose displacement is part of the guard's offset, or there are none.</summary>
    private static Position? CountDisplacementOf(OccursSpec table) =>
        table is { Depending: { } count, DependingOccurrence: { Arity: > 0, Constants: null } occurrence }
            ? new PositionOffset(new PositionConstant(0), [.. count.SubscriptLevels().Zip(occurrence.Positions, (level, index) =>
                new OffsetTerm(index, RecordLayout.PhysicalOccurrenceWidth(level), new OccurrenceBound(level.Occurs ?? 1, Odo: null)))])
            : null;

    private static bool InTable(DataItem item)
    {
        for (var d = item; d is not null; d = d.Parent) if (d.Occurs is not null) return true;
        return false;
    }

    /// <summary>Whether <paramref name="item"/> is <paramref name="entry"/> or lies beneath it.</summary>
    private static bool Within(DataItem item, DataItem entry)
    {
        for (var d = item; d is not null; d = d.Parent) if (ReferenceEquals(d, entry)) return true;
        return false;
    }

    /// <summary>The plan of one description entry, whose image is <see cref="RecordLayout.PhysicalWidth"/> bytes: a record description entry, or, for a file with no
    /// record description entry (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2c), the data description entry of a READ INTO or WRITE FROM identifier, which may be any item
    /// of its record: the offsets are the entry's own.</summary>
    public static RecordPlanModel Of(DataItem record)
    {
        if (IsWholeItem(record)) return new RecordPlanModel(0, [new PlanStep(KindOf(record), 0, 0, record.Pic)], WholeItem: true);
        var windows = new List<(long StartBit, long Bits, DataItem Leaf, PlanGuard? Guard)>();
        var occurrences = new List<(int Start, int End, PlanGuard Guard)>();
        CollectOne(record, record, 0, null, windows, occurrences, new RecordOffsets(record));
        // Memory order, then the order written (a stable sort over the depth-first walk).
        var ordered = windows.Select((w, i) => (w, i)).OrderBy(p => p.w.StartBit).ThenBy(p => p.i).Select(p => p.w).ToList();

        int width = RecordLayout.PhysicalWidth(record);
        var steps = new List<PlanStep>();
        int at = 0;   // the first byte no step covers
        for (int i = 0; i < ordered.Count; i++)
        {
            var (startBit, bits, leaf, guard) = ordered[i];
            int first = RecordLayout.ItemSize(startBit / 8);
            if (first < at) continue;   // overlaps an item already placed: its bytes are converted once
            if (BitLayout.IsBitLeaf(leaf))
            {
                // A run: every following bit item that starts in a byte the run already reaches.
                var run = new List<int> { RecordLayout.ItemSize(startBit), RecordLayout.ItemSize(bits) };
                int end = RecordLayout.ItemSize((startBit + bits - 1) / 8);
                while (i + 1 < ordered.Count && BitLayout.IsBitLeaf(ordered[i + 1].Leaf) && ordered[i + 1].StartBit / 8 <= end)
                {
                    i++;
                    run.Add(RecordLayout.ItemSize(ordered[i].StartBit));
                    run.Add(RecordLayout.ItemSize(ordered[i].Bits));
                    end = Math.Max(end, RecordLayout.ItemSize((ordered[i].StartBit + ordered[i].Bits - 1) / 8));
                }
                if (first > at) steps.Add(new PlanStep(RecordStepKind.Raw, at, first - at));
                steps.Add(new PlanStep(RecordStepKind.BitRun, first, end - first + 1, Bits: [.. run]));
                at = end + 1;
                continue;
            }
            int length = leaf.ByteWidth;
            if (length <= 0) continue;
            if (first > at) steps.Add(new PlanStep(RecordStepKind.Raw, at, first - at));
            steps.Add(new PlanStep(KindOf(leaf), first, length, leaf.Pic, Guard: guard));
            at = first + length;
        }
        if (at < width) steps.Add(new PlanStep(RecordStepKind.Raw, at, width - at));
        // An entry has one table of a variable number of occurrences: nothing but its own subordinates may follow it (§2002:13.16.36.2 SR20).
        var varying = RecordTree.SelfAndDescendantsOf(record).Select(d => d.OccursSpec).FirstOrDefault(o => o is { DependingOperand: not null, Depending: not null });
        bool inside = varying is not null && Within(varying.Depending!, record);
        return new RecordPlanModel(width, Merge(Guarded(steps, occurrences)), inside ? null : varying, inside ? CountDisplacementOf(varying!) : null);
    }

    /// <summary>The bytes between items and after the last one belong to the occurrence of an OCCURS DEPENDING ON table they lie in: each raw
    /// step is cut at the bounds of the occurrences and each piece takes its occurrence's guard.</summary>
    private static List<PlanStep> Guarded(List<PlanStep> steps, List<(int Start, int End, PlanGuard Guard)> occurrences)
    {
        if (occurrences.Count == 0) return steps;
        var guarded = new List<PlanStep>();
        foreach (var step in steps)
        {
            if (step.Kind is not RecordStepKind.Raw || step.Guard is not null) { guarded.Add(step); continue; }
            int end = step.Offset + step.Length;
            var cuts = occurrences.SelectMany(o => new[] { o.Start, o.End }).Where(c => c > step.Offset && c < end).Append(end).Distinct().Order().ToList();
            int from = step.Offset;
            foreach (int cut in cuts)
            {
                var within = occurrences.Where(o => o.Start <= from && from < o.End).Select(o => o.Guard).FirstOrDefault();
                guarded.Add(step with { Offset = from, Length = cut - from, Guard = within });
                from = cut;
            }
        }
        return guarded;
    }

    /// <summary>Adjacent raw steps of one guard are one raw window.</summary>
    private static List<PlanStep> Merge(List<PlanStep> steps)
    {
        var merged = new List<PlanStep>();
        foreach (var step in steps)
            if (step.Kind is RecordStepKind.Raw && merged.Count > 0 && merged[^1].Kind is RecordStepKind.Raw && Equals(merged[^1].Guard, step.Guard))
                merged[^1] = merged[^1] with { Length = merged[^1].Length + step.Length };
            else merged.Add(step);
        return merged;
    }

    /// <summary>The elementary items beneath <paramref name="item"/>, with the bit each starts at in the record: every occurrence of
    /// a table.</summary>
    private static void Collect(DataItem record, DataItem item, long bitDelta, PlanGuard? guard, List<(long, long, DataItem, PlanGuard?)> windows,
        List<(int Start, int End, PlanGuard Guard)> occurrences, RecordOffsets offsets)
    {
        if (item.Occurs is { } occurs)
        {
            long stride = item.HasBitDescendant ? BitLayout.StrideBits(item) : RecordLayout.Product(RecordLayout.PhysicalOccurrenceWidth(item), BitLayout.BitsPerCharacter);
            var table = item.OccursSpec is { DependingOperand: not null, Depending: { } count } spec ? (spec, count) : default;
            for (int k = 0; k < occurs; k++)
            {
                var occurrence = guard;
                if (table.spec is not null)
                {
                    // The table lies outside every other (UnplannableReason), so no delta lies before its first occurrence: its offset is its own.
                    occurrence = Within(table.count, record)
                        ? new PlanGuard((offsets.OffsetInEntry(table.count) ?? 0) + RecordLayout.OccurrenceDisplacement(table.count, table.spec.DependingOccurrence.Constants ?? []), table.count.ByteWidth, table.count.Pic!, table.spec.Min, occurs, k + 1)
                        : new PlanGuard(-1, 0, null, table.spec.Min, occurs, k + 1);
                    int start = RecordLayout.OccurrenceAt(offsets.OffsetInEntry(item) ?? 0, k, RecordLayout.PhysicalOccurrenceWidth(item));
                    occurrences.Add((start, start + RecordLayout.PhysicalOccurrenceWidth(item), occurrence));
                }
                CollectOne(record, item, RecordLayout.Plus(bitDelta, RecordLayout.Product(k, stride)), occurrence, windows, occurrences, offsets);
            }
        }
        else CollectOne(record, item, bitDelta, guard, windows, occurrences, offsets);
    }

    private static void CollectOne(DataItem record, DataItem item, long bitDelta, PlanGuard? guard, List<(long, long, DataItem, PlanGuard?)> windows,
        List<(int Start, int End, PlanGuard Guard)> occurrences, RecordOffsets offsets)
    {
        if (item.IsElementary)
        {
            bool bit = BitLayout.IsBitLeaf(item);
            // A record holding usage bit items is laid out by the bit walk (§2023:8.5.1.6.3), which places every item of it, the characters after
            // a run of bits included; any other record by the byte walk (an overlay the bit walk cannot place falls back to it).
            long start = record.HasBitDescendant ? BitLayout.StartBitOf(record, item) : -1;
            if (start < 0 && bit) return;   // a bit item the layout walk cannot place (reported where the layout is)
            if (start < 0) start = RecordLayout.Product(offsets.OffsetInEntry(item) ?? 0, BitLayout.BitsPerCharacter);
            // Both walks answer the first occurrence's place, so a table's later occurrences are all in the delta.
            windows.Add((RecordLayout.Plus(start, bitDelta), bit ? item.Pic!.Length : RecordLayout.Product(item.ByteWidth, BitLayout.BitsPerCharacter), item, guard));
            return;
        }
        foreach (var child in item.Children) Collect(record, child, bitDelta, guard, windows, occurrences, offsets);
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
