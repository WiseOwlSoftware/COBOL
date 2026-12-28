// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// A long item that statements treat part by part is held in a character area. A slice is a subset of its item (ISO §2023:8.4.3.3.4 GR5), and a STRING changes only the positions
/// it writes (§2023:14.9.43.4 GR7), so the statement reaches those positions and no other: in an area it costs them (<c>CharacterArea.StoreSlice</c>, <c>StringTransfer</c>). An
/// elementary item held as a string would be copied at each store, and a group held as its leaves would be composed at each read and distributed at each store, so a loop over a
/// long item would be quadratic in its length. The area is the one form of storage several descriptions share (<see cref="RedefinesTier.StringCanonical"/>); here the item, with
/// everything subordinate to it, has it to itself. Content whose length varies stands in a cell instead (<see cref="NeedsCell"/>).
/// <para>The form changes no result of the program, so an item it does not reach (<see cref="CanHold"/>) is treated through a copy and differs in time alone.</para>
/// <para>What a level-66 THROUGH alias renames in a record with a bit item is held in an area whatever its length: §2023:8.5.1.6.3 packs same-level bit items into shared bytes, so
/// no row of leaves is the storage the alias stands for, and only an area holds its bytes (§2023:13.18.45.4 GR2).</para>
/// </summary>
internal static class PartwiseAreas
{
    /// <summary>The fewest positions of an item that is held in an area for its parts' sake. Below it a copy of the item costs no more than the area's own bookkeeping: measured
    /// at 1 to 100,000 positions, an area is up to 17 % slower on an item of 64 positions or fewer that is also moved as a whole, and at 100 or more it is never over 5 % slower.
    /// The same number serves a group with numbers: an ADD to one takes some 40 ns longer in the area, and one store by parts some 250 ns less at 200 positions, 700 at 1,000.</summary>
    internal const int LeastPositions = 100;

    /// <summary>Give each item of <paramref name="references"/>, which <paramref name="data"/>'s source element declares, an area of its own when it can have one, or, where only a
    /// cell holds the content (<see cref="NeedsCell"/>), its record a cell. A level-66
    /// THROUGH alias is a window of the smallest group that holds what it renames (§2023:13.18.45.4 GR2), so that group has the area. An outer item is claimed before one inside
    /// it, which is then a view of the outer's area. The groups the bit-holding aliases rename (<see cref="RenamedWithBits"/>) are claimed with them.</summary>
    public static void Claim(DataBinder data, IEnumerable<(DataItem Item, PartUse Use)> references)
    {
        var renamed = RenamedWithBits(data);
        foreach (var item in references.Where(static r => IsServed(r.Item, r.Use)).Select(static r => Storage(r.Item)).OfType<DataItem>()
            .Concat(renamed).Distinct().OrderBy(Depth))
        {
            bool always = renamed.Contains(item);
            if (always && item.Class is { Tier: RedefinesTier.StringCanonical }) continue;   // in an area already, whose window the alias is
            if (NeedsCell(item) || always && !CanHold(item, leastPositions: 0))
            {
                if (!data.AlreadyInACell(item.Root) && item.Root.ResidentCarrier is null && DataBinder.CellCanCarry(item.Root) && data.ForceStringCanonical(item.Root, "item treated part by part") is { } cell)
                    data.State.StorageTier.ClaimAddressableCell(cell);
                continue;
            }
            if (!CanHold(item, always ? 0 : LeastPositions)) continue;
            var cls = new RedefinesClass { Canonical = item };
            cls.Members.Add(item);
            cls.Classify(RedefinesTier.StringCanonical, RecordLayout.OccupiedBytes(item), rejectReason: null);
            RedefinesClassLayout.AssignClassOffsets(item, 0, cls);
            foreach (var number in RecordTree.LeavesOf(item).Where(static leaf => leaf.Pic is { Category: PicCategory.Numeric })) data.State.ImageForcedItems.Add(number);
            if (item.ActivationLocal is not null) data.Linkage.SuppressRootField(cls.BackingClrName);   // emitted as a local of the method
        }
    }

    /// <summary>Whether an area makes the <paramref name="use"/> of <paramref name="item"/> cheaper. An elementary item that is only read by parts stays a string, whose slice costs the slice.
    /// A group sent whole is composed of its elementary items as often as it is sent, which an occurs-depending group repeats for every occurrence, so that one is given an area.</summary>
    private static bool IsServed(DataItem item, PartUse use) => use switch
    {
        PartUse.Stored => true,
        PartUse.Read => item.IsGroup || item.Renames is not null,
        _ => item.IsGroup && RecordTree.DescendantsOf(item).Any(static d => d.OccursSpec?.DependingOperand is not null),
    };

    /// <summary>The smallest group that holds what each level-66 THROUGH alias of the source element renames, for the records that hold a bit item.</summary>
    private static HashSet<DataItem> RenamedWithBits(DataBinder data) =>
        [.. data.Forests.AllItems().Where(owner => owner.Renames66.Count > 0 && data.State.Forest.DeclaringDepth(owner) == 0 && owner.Root.HasBitDescendant)
            .SelectMany(static owner => owner.Renames66).Select(static alias => alias.Renames?.Holder).OfType<DataItem>()];

    /// <summary>The item whose storage a reference to <paramref name="item"/> reaches: the item itself, what a level-66 entry renames, or, for a table of bit items, the group in
    /// whose bytes its occurrences are packed (§2023:8.5.1.6.3). Null for an entry whose operands were refused.</summary>
    private static DataItem? Storage(DataItem item)
    {
        var held = item.Renames is not { } renames ? item : renames.IsAlias ? renames.From : renames.Holder;
        while (held is { IsTable: true, Parent: { } group } && IsPackedInBits(held)) held = group;
        return held;
    }

    private static int Depth(DataItem item)
    {
        int depth = 0;
        for (var up = item.Parent; up is not null; up = up.Parent) depth++;
        return depth;
    }

    /// <summary>Whether the content of <paramref name="item"/> is of the kind only a <c>StorageCell</c> holds in place: a dynamic-length item, whose content is a component of the
    /// cell and grows there (§2023:8.5.1.10.3); an element of a dynamic-capacity table, which is a cell; and a long item of a strongly-typed group with a pointer or an object
    /// reference, whose content crosses as its leaves.</summary>
    private static bool NeedsCell(DataItem item) =>
        HasOwnStorage(item) && item.Class is not { IsCellBacked: true }
        && (item is { IsElementary: true, IsDynamicLength: true } ? item.DynMaxSize * (long)item.ImageUnit >= LeastPositions
            : RecordLayout.ExactByteWidth(item) >= LeastPositions
                && (item.IsDynamicTable || item.IsElementary && StrongTypeModel.StrongRoot(item) is { } strong && ActivationCrossing.LeafCarried(strong)));

    /// <summary>Whether <paramref name="item"/>'s storage is its source element's own, in no storage of another kind. A linkage item is, unless it is a formal parameter, which
    /// stands in its argument's storage (ISO §2023:14.2.3 GR8): the RETURNING item is the activation's own, which it delivers at return.</summary>
    private static bool HasOwnStorage(DataItem item) =>
        item is { IsCompilerTemp: false, IsBased: false } && item.Root is { IsBased: false, ResidentCarrier: null, Class: not { BasedPointerField: not null } }
        && item.Root.RootSection is EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.File or EntrySection.Linkage;

    /// <summary>Whether <paramref name="item"/> is long enough (<paramref name="leastPositions"/>) and can be the one member of a class: storage of its element's own, in no class, every
    /// elementary item of which is laid out in bytes (<see cref="IsLaidOut"/>). A table has one area for its occurrences, whatever stands beside it: the items beside it stay as they
    /// are.
    /// <para>A number in such a group is its bytes, which each reference to it converts, as in a REDEFINES class. The alternative is worse by an order: a group held as its leaves is
    /// composed, every number converted and every position copied, at each reference to a part of it.</para></summary>
    private static bool CanHold(DataItem item, int leastPositions) =>
        item.Class is null && HasOwnStorage(item)
        && RecordLayout.ExactByteWidth(item) >= leastPositions
        && !(StrongTypeModel.StrongRoot(item) is { } strong && ActivationCrossing.LeafCarried(strong))
        && !(item.IsTable && IsPackedInBits(item))
        && (item.IsElementary ? item.Pic is { Category: not PicCategory.Numeric } && IsLaidOut(item)
            : RecordTree.DescendantsOf(item).All(static d => !d.IsDynamicTable && d.Class is not { IsCellBacked: true } && (d.IsGroup || IsLaidOut(d))));

    /// <summary>Whether <paramref name="item"/>'s occurrences are packed with the bits beside them (§2023:8.5.1.6.3): of usage bit, or a bit group.</summary>
    private static bool IsPackedInBits(DataItem item) => item.OperandPic is { Usage: Usage.Bit };

    /// <summary>An elementary item whose value is bytes at a place of its own in the area: not a pointer or an object reference, nor an item whose length varies.</summary>
    private static bool IsLaidOut(DataItem item) =>
        item is { IsDynamicLength: false, IsAnyLength: false } && RedefinesClassLayout.ByteWindowResidueOf(item) is null && !SlotWindow.CarriedBySlot(item);
}
