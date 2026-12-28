// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// What makes the cell of a formal parameter the storage of its argument when the two groups are compatible and arranged differently, such as a
/// fixed table opposite a dynamic-capacity one. ISO §2023:14.2.3 GR8: "the activated runtime element operates as if the formal parameter occupies
/// the same storage area as the argument". The formal's description needs its positions side by side, which the argument's are not, so the formal
/// has a cell whose characters are only a working copy: a reference first takes the positions it names from the argument (<see cref="Pull(Span{char}, long, long)"/>), and a
/// store gives the argument the positions it wrote, and no others (<see cref="Push(ReadOnlySpan{char}, long, long)"/>). A component is the argument's own. Whoever reaches the
/// argument in another way, by a second formal, a global or external name or a nested call, therefore sees each store at once, and the formal sees
/// theirs.
/// <para>A fixed table opposite a dynamic-capacity table shows an occurrence past the capacity as the element the table creates when it is INITIALIZED
/// (§2023:8.5.1.9.5) and as spaces otherwise; a store there is a receiving reference, which creates the occurrence (§2023:8.5.1.9.3).</para>
/// </summary>
/// <param name="plan">Which storage of the argument each position and component of the formal is.</param>
/// <param name="source">Where the argument, or the element this view is of, is.</param>
/// <param name="argument">The area the argument states; null for the view of a table's element.</param>
internal sealed class StorageView(StorageViewPlan plan, ArgumentStorage source, CellPointer? argument = null)
{
    /// <summary>The area the argument states, null for the element of a table.</summary>
    public CellPointer? Argument { get; } = argument;

    /// <summary>How many components the formal's description has.</summary>
    public int ComponentCount => plan.ComponentCount;

    /// <summary>How many characters this thread has taken from arguments and given to them. What a test counts: a reference costs what it names, not
    /// what the group holds.</summary>
    [ThreadStatic]
    internal static long PositionsMoved;

    /// <summary>Take bits [<paramref name="from"/>, <paramref name="to"/>) of the formal from the argument into <paramref name="area"/>, the characters
    /// of the formal's cell.</summary>
    public void Pull(Span<char> area, long from, long to) => Pull(plan, 0, source.Cell(Missing.Shown), source.Bit, source.Component, area, from, to);

    private static void Pull(StorageViewPlan plan, long origin, StorageCell? cell, long bit, int component, Span<char> area, long from, long to)
    {
        for (int r = plan.RunAt(from - origin); r < plan.Runs.Length && origin + plan.Runs[r].At < to; r++)
        {
            var run = plan.Runs[r];
            long start = origin + run.At, low = Math.Max(from, start), high = Math.Min(to, start + run.Length);
            if (low >= high) continue;
            if (run.Element is { } element)
                for (long n = (low - start) / run.Stride, last = (high - 1 - start) / run.Stride; n <= last; n++)
                {
                    long at = start + n * run.Stride;
                    Pull(element, at, ArgumentStorage.OccurrenceOf(cell, component + (int)run.Source, (int)n + 1, Missing.Shown), 0, 0,
                        area, Math.Max(low, at), Math.Min(high, at + run.Stride));
                }
            else if (cell is null) Copy(plan.Blank, low - origin, area, low, high - low);
            else cell.ReadBits(bit + run.Source + (low - start), area, low, high - low);
        }
    }

    /// <summary>Give the argument bits [<paramref name="from"/>, <paramref name="to"/>) of the formal, which a store has just written into
    /// <paramref name="area"/>.</summary>
    public void Push(ReadOnlySpan<char> area, long from, long to) => Push(plan, 0, source.Cell(Missing.Created), source.Bit, source.Component, area, from, to);

    private static void Push(StorageViewPlan plan, long origin, StorageCell? cell, long bit, int component, ReadOnlySpan<char> area, long from, long to)
    {
        if (cell is null) return;   // the argument's table could not create the occurrence: a store into no storage is lost
        for (int r = plan.RunAt(from - origin); r < plan.Runs.Length && origin + plan.Runs[r].At < to; r++)
        {
            var run = plan.Runs[r];
            long start = origin + run.At, low = Math.Max(from, start), high = Math.Min(to, start + run.Length);
            if (low >= high) continue;
            if (run.Element is { } element)
                // the highest occurrence first: its creation creates every lower one
                for (long n = (high - 1 - start) / run.Stride, first = (low - start) / run.Stride; n >= first; n--)
                {
                    long at = start + n * run.Stride;
                    Push(element, at, ArgumentStorage.OccurrenceOf(cell, component + (int)run.Source, (int)n + 1, Missing.Created), 0, 0,
                        area, Math.Max(low, at), Math.Min(high, at + run.Stride));
                }
            else cell.WriteBits(area, low, bit + run.Source + (low - start), high - low);
        }
    }

    /// <summary>Create the occurrences of the argument's tables that the table of the formal which is bits [<paramref name="at"/>,
    /// <paramref name="at"/> + <paramref name="length"/>) lies in, and none of that table's own.</summary>
    public void Create(long at, long length)
    {
        var (part, cell, bit, component) = (plan, source.Cell(Missing.Created), source.Bit, source.Component);
        while (cell is not null && part.RunAt(at) is var r && r < part.Runs.Length && part.Runs[r] is var run && run.At <= at)
        {
            if (run.Element is not { } element)
            {
                cell.CreateOccurrences(bit + run.Source + (at - run.At), length);
                return;
            }
            if (run.Length <= length) return;   // the table itself
            long n = (at - run.At) / run.Stride;
            cell = ArgumentStorage.OccurrenceOf(cell, component + (int)run.Source, (int)n + 1, Missing.Created);
            (part, bit, component, at) = (element, 0, 0, at - run.At - n * run.Stride);
        }
    }

    /// <summary>Copy <paramref name="count"/> bits, whole characters where both ends are.</summary>
    public static void Copy(ReadOnlySpan<char> from, long fromBit, Span<char> to, long toBit, long count)
    {
        const int bits = StorageViewPlan.BitsPerByte;
        PositionsMoved += (count + bits - 1) / bits;
        var source = from[(int)(fromBit / bits)..];
        var target = to[(int)(toBit / bits)..];
        if (fromBit % bits == 0 && toBit % bits == 0 && count % bits == 0) source[..(int)(count / bits)].CopyTo(target);
        else CobolBits.StoreWindow(target, (int)(toBit % bits), CobolBits.ReadWindow(source, (int)(fromBit % bits), checked((int)count)));
    }

    /// <summary>Where component <paramref name="ordinal"/> of the formal is: a component of the argument's <c>Cell</c>; nowhere (no cell), when it lies in
    /// an occurrence the argument's table does not have; or in the formal's own cell (<c>Own</c>), when it has no counterpart or is a table the
    /// argument holds in another form.</summary>
    private (StorageCell? Cell, int Ordinal, bool Own) Component(int ordinal, Missing missing)
    {
        var (at, cell, first) = (plan, source.Cell(missing), source.Component);
        while (at.TryPart(ordinal, out var part))
        {
            if (part.Kind is StorageViewPlan.PartKind.Same) return (cell, first + part.Source, false);
            if (part.Kind is not StorageViewPlan.PartKind.Occurrences) break;
            int n = (ordinal - part.First) / part.Each;
            cell = ArgumentStorage.OccurrenceOf(cell, first + part.Source, n + 1, missing);
            (at, first, ordinal) = (part.Element, 0, (ordinal - part.First) % part.Each);
        }
        return (null, ordinal, true);
    }

    /// <summary>What slot <paramref name="key"/> of <paramref name="own"/>, the formal's cell, holds.</summary>
    public object? SlotAt(StorageCell own, int key)
    {
        int ordinal = StorageCell.OrdinalOf(key);
        // a table in an occurrence that does not exist is not one a store may be made into, though it shows what the created one would hold
        var at = Component(ordinal, StorageCell.IsTableKey(key) ? Missing.None : Missing.Shown);
        if (at.Cell is { } cell) return cell.SlotAt(StorageCell.KeyLike(key, at.Ordinal));
        if (!StorageCell.IsTableKey(key)) return at.Own ? own.OwnSlotAt(key) : null;
        // a table the argument holds in another form, or in an occurrence that does not exist yet: the formal's own table, laid over it
        if (own.OwnSlotAt(key) is not CobolDynTable<StorageCell> table) return null;
        if (!table.HasStorage && StorageOf(ordinal) is { } storage) table.LayOver(storage);
        return table;
    }

    /// <summary>Set slot <paramref name="key"/> of <paramref name="own"/>, the formal's cell; a store into no storage is lost.</summary>
    public void SetSlotAt(StorageCell own, int key, object? value, string? image)
    {
        var at = Component(StorageCell.OrdinalOf(key), Missing.Created);
        if (at.Cell is { } cell) cell.SetSlotAt(StorageCell.KeyLike(key, at.Ordinal), value, image);
        else if (at.Own || StorageCell.IsTableKey(key)) own.SetOwnSlotAt(key, value, image);
    }

    /// <summary>Store <paramref name="value"/>, the content of a dynamic-length item or a dynamic-capacity table of the formal's description, as
    /// component <paramref name="ordinal"/>.</summary>
    public void SetComponent(StorageCell own, int ordinal, object? value)
    {
        var at = Component(ordinal, Missing.Created);
        if (at.Cell is { } cell) cell.SetComponent(at.Ordinal, value);
        else if (!at.Own) return;   // a store into no storage is lost
        else own.SetOwnComponent(ordinal, value);
    }

    /// <summary>The storage of the argument that table <paramref name="ordinal"/> of the formal lies over; null when it has no counterpart.</summary>
    private TableStorage<StorageCell>? StorageOf(int ordinal)
    {
        var (at, area) = (plan, source);
        while (at.TryPart(ordinal, out var part))
        {
            int component = area.Component + part.Source;
            if (part.Kind is StorageViewPlan.PartKind.Counted) return new CountedTable(area, part);
            if (part.Kind is not StorageViewPlan.PartKind.Occurrences) return new RearrangedTable(area, component, part.Element);
            (at, area, ordinal) = (part.Element, new OccurrenceStorage(area, component, (ordinal - part.First) / part.Each + 1), (ordinal - part.First) % part.Each);
        }
        return null;
    }

    /// <summary>The storage of a dynamic-capacity table over component <paramref name="ordinal"/> of <paramref name="area"/>, a dynamic-capacity table
    /// too.</summary>
    private sealed class RearrangedTable(ArgumentStorage area, int ordinal, StorageViewPlan element) : TableStorage<StorageCell>
    {
        public override CobolDynTable<StorageCell>? Table(bool receiving) =>
            ArgumentStorage.TableAt(area.Cell(receiving ? Missing.Created : Missing.Shown), ordinal);

        public override StorageCell Over(int occurrence, StorageCell formed, bool created) =>
            formed.LieOver(new StorageView(element, new OccurrenceStorage(area, ordinal, occurrence)));
    }

    /// <summary>The storage of a dynamic-capacity table over a fixed one, which is "treated as though it were a dynamic-capacity table"
    /// (§2023:8.5.1.12.3). The fixed table has no room for more occurrences, so those the formal creates past its end are the formal's own, and it
    /// keeps the positions of one the formal deletes, space filled as §2023:14.6.9.2 fills the occurrences a sending table lacks.</summary>
    private sealed class CountedTable(ArgumentStorage area, StorageViewPlan.Part part) : TableStorage<StorageCell>
    {
        public override int? Occurs => part.Occurs;

        public override void Create() =>
            area.Cell(Missing.Created)?.CreateOccurrences(area.Bit + part.At, part.Stride * part.Occurs);

        public override StorageCell Over(int occurrence, StorageCell formed, bool created)
        {
            if (occurrence > part.Occurs) return formed;
            var content = created ? formed.CopyWhole() : null;
            formed.LieOver(new StorageView(part.Element,
                new PartStorage(area, area.Bit + part.At + (occurrence - 1) * part.Stride, area.Component + part.Source + (occurrence - 1) * part.Each)));
            if (content is not null) formed.StoreArea(0, content, 0, formed.ViewedComponents);
            return formed;
        }

        public override void Deleted(ReadOnlySpan<StorageCell> elements, int first)
        {
            for (int k = 0; k < elements.Length && first + k <= part.Occurs; k++) SpaceFill(elements[k], part.Element);
        }

        /// <summary>Space fill <paramref name="cell"/>, laid out as the formal of <paramref name="plan"/> is: a dynamic-length item is empty and a
        /// dynamic-capacity table has its minimum capacity, its elements space filled.</summary>
        private static void SpaceFill(StorageCell cell, StorageViewPlan plan)
        {
            cell.StoreWindow(1, cell.Length, plan.Blank);
            for (int k = 0; k < plan.ComponentCount; k++)
                if (ArgumentStorage.TableAt(cell, k) is { } table)
                    table.Recreate<StorageViewPlan?>([], plan.ElementOf(k), static (element, inner) =>
                    {
                        if (inner is not null) SpaceFill(element, inner);
                        return element;
                    });
                else cell.SetDynAt(k, "");
        }
    }
}

/// <summary>What a reference to an occurrence past the capacity of a dynamic-capacity table finds.</summary>
internal enum Missing
{
    /// <summary>Nothing.</summary>
    None,

    /// <summary>For a sending reference: the element the table would create, when the table says which (<see cref="CobolDynTable{T}.CreatedOccurrence"/>),
    /// and nothing otherwise. It is no storage: a store into it is lost.</summary>
    Shown,

    /// <summary>For a receiving reference: the occurrence, which it creates (§2023:8.5.1.9.3).</summary>
    Created,
}

/// <summary>Where storage of an argument is: a bit and a component ordinal of a cell. The cell is looked up at each reference, because an occurrence of a
/// dynamic-capacity table can be deleted, and created anew, while the formal that names it is in use.</summary>
/// <param name="bit">The first bit.</param>
/// <param name="component">The ordinal of the first component.</param>
internal abstract class ArgumentStorage(long bit, int component)
{
    /// <summary>The first bit.</summary>
    public long Bit => bit;

    /// <summary>The ordinal of the first component.</summary>
    public int Component => component;

    /// <summary>The cell; null when it is in an occurrence that does not exist and <paramref name="missing"/> gives none.</summary>
    public abstract StorageCell? Cell(Missing missing);

    /// <summary>The dynamic-capacity table that is component <paramref name="ordinal"/> of <paramref name="cell"/>, null when there is none.</summary>
    public static CobolDynTable<StorageCell>? TableAt(StorageCell? cell, int ordinal) => cell?.SlotAt(StorageCell.TableKey(ordinal)) as CobolDynTable<StorageCell>;

    /// <summary>Occurrence <paramref name="n"/> of table <paramref name="ordinal"/> of <paramref name="cell"/>; past the capacity, what
    /// <paramref name="missing"/> says.</summary>
    public static StorageCell? OccurrenceOf(StorageCell? cell, int ordinal, int n, Missing missing)
    {
        if (TableAt(cell, ordinal) is not { } table) return null;
        if (n <= table.Capacity) return table.RefSending(n);
        if (missing is not Missing.Created) return missing is Missing.Shown ? table.CreatedOccurrence(n) : null;
        table.RefReceiving(n);
        return n <= table.Capacity ? table.RefSending(n) : null;
    }
}

/// <summary>The area an argument states.</summary>
internal sealed class AreaStorage(CellPointer area) : ArgumentStorage(area.Offset * StorageViewPlan.BitsPerByte, area.DynBase)
{
    // the argument's storage can end while the formal is in use (FREE of a based item): the reference then fails as one through the argument's own name does
    public override StorageCell Cell(Missing missing) => CobolPtr.Deref(area, 0);
}

/// <summary>Occurrence <paramref name="n"/> of the dynamic-capacity table <paramref name="ordinal"/> of <paramref name="area"/>, a cell of its own.</summary>
internal sealed class OccurrenceStorage(ArgumentStorage area, int ordinal, int n) : ArgumentStorage(0, 0)
{
    public override StorageCell? Cell(Missing missing) => OccurrenceOf(area.Cell(missing), ordinal, n, missing);
}

/// <summary>A part of <paramref name="area"/>, in the same cell.</summary>
internal sealed class PartStorage(ArgumentStorage area, long bit, int component) : ArgumentStorage(bit, component)
{
    public override StorageCell? Cell(Missing missing) => area.Cell(missing);
}
