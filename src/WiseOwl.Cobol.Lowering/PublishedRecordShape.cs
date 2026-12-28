// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// The shape of the record a host entry publishes for a group, read off the group's description:
/// whether a record is published (<see cref="Renders"/>), which form carries it across the boundary (its image; the variable-length
/// carrier when it <see cref="HoldsComponents"/>; the cell area when it <see cref="HoldsSlots"/>), its members with their component
/// ordinals and bit positions, the DEPENDING ON item a table counts by, and a member's host tree type. The record's emitter
/// (<see cref="PublishedRecordEmitter"/>) declares the record by these facts and the host entry (<see cref="HostEntryEmitter"/>)
/// passes it by them.
/// </summary>
internal static class PublishedRecordShape
{
    /// <summary>Whether a host entry publishes a record for <paramref name="group"/>. No group with an ANY LENGTH member; otherwise a fixed group always: an OCCURS
    /// DEPENDING ON table is held (its storage is the maximum allocation, ISO §2023:8.5.1.8, the image the CALL lane's text
    /// crossing carries), and so is a pointer or object reference (its managed slot, <see cref="HoldsSlots"/>). A
    /// VARIABLE-LENGTH group (<see cref="HoldsComponents"/>) whenever the CALL lane carries it, its current extent
    /// composes (<see cref="ImageCapability.extension(DataItem).CurrentExtentTransferImageCapable"/>: the current-extent member law with a reference
    /// leaf a fixed placeholder; for a group holding no reference it is the §2023:8.5.1.12 carrier's own
    /// <see cref="ImageCapability.extension(DataItem).CurrentExtentImageCapable"/>), as the CALL lane's variable-length carrier (<c>CobolVarGroup</c>, <see cref="PublishedRecordMethods.Var"/>)
    /// or, when it also holds a pointer or object reference, as the CALL lane's cell AREA holding the references and the
    /// components together (<see cref="PublishedRecordMethods.Area"/>).
    /// <para><b>There is no restriction under ISO §2023:14.2.3 GR13</b> (which obliges the implementor to state
    /// any restrictions, not to have one): a group holding both a variable-length component and a pointer or object-reference
    /// member publishes an entry: the COBOL boundary has a crossing form for it
    /// (<c>ActivationCrossing.LeafCarried</c>, <c>StorageCell.CopyArea</c>) and the record emitter composes the area. The record
    /// builds the area itself, the description's own fresh cell (<c>DataEmitter.FreshArea</c>, so the tables it holds are
    /// the description's), the variable-length carrier distributed into it (<c>StorageCell.StoreVarGroupAt</c>), each
    /// reference in its managed slot (<c>__PutSlots</c>, a dynamic-capacity table's element cells included), and reads it
    /// back by the same walk (<c>__TryGetArea</c>). <c>HostEntryShapeDriftTests</c> pins the entry.</para></summary>
    internal static bool Renders(DataItem group) =>
        group.IsGroup && RecordTree.DescendantsOf(group).Where(Occupies).All(d => !d.IsAnyLength)
        && (!HoldsComponents(group) || group.CurrentExtentTransferImageCapable);

    /// <summary>Whether <paramref name="item"/> is or holds a §2023:8.5.1.12 VARIABLE-LENGTH component, a dynamic-length
    /// elementary item or a dynamic-capacity table (<see cref="CellComponents"/>, the data model's one enumeration of
    /// them), so a group of it crosses as the CALL lane's variable-length carrier, never as its image alone.</summary>
    internal static bool HoldsComponents(DataItem item) => CellComponents.PerOccurrence(item) > 0;

    /// <summary>The components of one occurrence of the record of <paramref name="group"/>, in ordinal order: the
    /// carrier's <c>Components</c> of a scope (the published record, or one element of a dynamic-capacity table,
    /// whose element is a scope of its own), placed by the description's layout (<see cref="CellComponents.InLayout"/>:
    /// a RETURNING item has no storage class whose offsets <see cref="CellComponents.Of"/> could read).</summary>
    internal static List<(DataItem Item, int At)> ComponentsOf(DataItem group) =>
        CellComponents.InLayout(group).Select(p => (p.Item, p.At)).ToList();

    /// <summary>The ordinal of each storage child's first component within its group <paramref name="group"/>'s
    /// components: those of the storage children before it, each times its occurrences, the order
    /// <see cref="CellComponents.Of"/> numbers them in.</summary>
    internal static IReadOnlyDictionary<DataItem, int> OrdinalsWithin(DataItem group)
    {
        var ordinals = new Dictionary<DataItem, int>(ReferenceEqualityComparer.Instance);
        long sum = 0;
        foreach (var c in group.StorageChildren)
        {
            ordinals.TryAdd(c, RecordLayout.ItemSize(sum));
            sum = RecordLayout.Plus(sum, RecordLayout.Times(CellComponents.PerOccurrence(c), c));
        }
        return ordinals;
    }

    /// <summary>The minimum capacity of a dynamic-capacity table, integer-4 of its FROM phrase ("If integer-4 is absent,
    /// a value of zero is assumed for it", ISO §2023:13.18.38.4 GR16).</summary>
    internal static int MinimumCapacity(DataItem table) => table.OccursSpec?.InitialCap ?? 0;

    /// <summary>Whether <paramref name="item"/> is or holds a member whose value rides a managed slot of its area rather
    /// than its bytes, a pointer or object reference (<see cref="SlotWindow.CarriedBySlot"/>, the data model's one
    /// test), so a group of it crosses as the CALL lane's cell area (<c>__Area</c>), never as its image alone.</summary>
    internal static bool HoldsSlots(DataItem item) =>
        SlotWindow.CarriedBySlot(item) || RecordTree.DescendantsOf(item).Any(SlotWindow.CarriedBySlot);

    /// <summary>The DEPENDING ON item of an OCCURS DEPENDING ON member <paramref name="table"/> whose count the record
    /// <paramref name="root"/> itself holds (data-name-1 inside the record, which §2023:13.18.38.3 SR20 places before the
    /// table) or null: a fixed table, or one whose data-name-1 is outside the record, whose property then holds the
    /// table's whole area, every occurrence the storage has (§2023:8.5.1.8; the image the boundary carries). A COBOL-2002
    /// data-name-1 written with subscripts (<see cref="OccursSpec.DependingOccurrence"/>) is an occurrence of a table, which the
    /// record's member properties do not hold as one item, so its table takes that whole-area form too.</summary>
    internal static DataItem? DependingInRecord(DataItem root, DataItem table) =>
        table.OccursSpec is { DependingOperand: not null, Depending: { } dep, DependingOccurrence.Arity: 0 } && RelativeBits(root, dep) >= 0 ? dep : null;

    /// <summary>The bit offset of <paramref name="item"/> from the start of its ancestor <paramref name="ancestor"/>
    /// (0 for the ancestor itself), summed along the parent chain over the one placement walk
    /// (<see cref="BitLayout.StartBitWithin"/>); -1 when <paramref name="item"/> is not under it. Asked only of a
    /// DEPENDING ON item and of a group holding an OCCURS DEPENDING ON table, neither of which lies in a table
    /// (§2023:13.18.38.3 2) and 1) b)), so each is one place.</summary>
    internal static int RelativeBits(DataItem ancestor, DataItem item)
    {
        int bits = 0;
        for (DataItem? d = item; d is not null; d = d.Parent)
        {
            if (ReferenceEquals(d, ancestor)) return bits;
            int at = d.Parent is null ? -1 : BitLayout.StartBitWithin(d.Parent, d);
            if (at < 0) return -1;
            bits += at;
        }
        return -1;
    }

    /// <summary>An entry that occupies storage of the record: a group or elementary item, never a condition-name or a
    /// RENAMES entry.</summary>
    internal static bool Occupies(DataItem d) => d.Level is not (66 or 88) && (d.IsGroup || d.IsElementary);

    /// <summary>The record's members: its named, non-redefining subordinates, in source order.</summary>
    internal static IEnumerable<DataItem> MembersOf(DataItem group) =>
        group.StorageChildren.Where(c => Occupies(c) && c.CobolName is not null);

    /// <summary>The width of the record's image in characters, one per byte of its storage.</summary>
    internal static int Width(DataItem group) => group.ByteWidth;

    /// <summary>The tree type a host value of <paramref name="type"/> has, and whether it is a reference annotated possibly null (an object reference, whose NULL is its
    /// initial state, §2023:13.18.63.4 GR4): the host types of the binder's <see cref="HostSurface"/>. A group's is its published record's,
    /// which its caller names.</summary>
    internal static (EmitType Type, bool NullableReference) HostTreeType(HostType type, DataItem description) => type.Kind switch
    {
        HostTypeKind.Dec => (RuntimeRefs.Types.CobolDec, false),
        _ when type.Carrier is { } carrier => (CarrierTypes.Of(carrier), carrier.Kind is CarrierKind.ObjectReference),
        _ => throw new InvalidOperationException($"PublishedRecordShape: '{description.CobolName}' ({type.Kind}) has no host tree type here"),   // partial function: the host type kinds a published record holds
    };
}
