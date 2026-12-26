// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// ⛔ A LONG ITEM THAT STATEMENTS TREAT PART BY PART IS HELD IN A CHARACTER AREA. A slice is a subset of its item (ISO §2023:8.4.3.3.4 GR5), and a STRING changes only the positions
/// it writes (§2023:14.9.43.4 GR7), so the statement reaches those positions and no other: in an area it costs them (<c>CharacterArea.StoreSlice</c>, <c>StringTransfer</c>). An
/// elementary item held as a string would be copied at each store, and a group held as its leaves would be composed at each read and distributed at each store, so a loop over a
/// long item would be quadratic in its length. The area is the one form of storage several descriptions share (<see cref="RedefinesTier.StringCanonical"/>); here the item, with
/// everything subordinate to it, has it to itself.
/// <para>The form changes no result of the program, so an item it does not reach (<see cref="CanHold"/>) is treated through a copy and differs in time alone.</para>
/// </summary>
internal static class PartwiseAreas
{
    /// <summary>The fewest positions of an item that is held in an area for its parts' sake. Below it a copy of the item costs no more than the area's own bookkeeping: measured
    /// at 1 to 100,000 positions, an area is up to 17 % slower on an item of 64 positions or fewer that is also moved as a whole, and at 100 or more it is never over 5 % slower.</summary>
    internal const int LeastPositions = 100;

    /// <summary>Give each item of <paramref name="references"/>, which <paramref name="data"/>'s source element declares, an area of its own when it can have one. An elementary item
    /// that is only read by parts stays a string, whose slice costs the slice. An outer item is claimed before one inside it, which is then a view of the outer's area. A table is
    /// claimed with the group it fills (<see cref="Filled"/>).</summary>
    public static void Claim(DataBinder data, IEnumerable<(DataItem Item, bool Stored)> references)
    {
        foreach (var item in references.Where(static r => r.Stored || r.Item.IsGroup).Select(static r => Filled(r.Item)).Distinct().OrderBy(Depth))
        {
            if (!CanHold(item)) continue;
            var cls = new RedefinesClass { Canonical = item };
            cls.Members.Add(item);
            cls.Classify(RedefinesTier.StringCanonical, RecordLayout.OccupiedBytes(item), rejectReason: null);
            RedefinesClassLayout.AssignClassOffsets(item, 0, cls);
            if (item.ActivationLocal is not null) data.Linkage.SuppressRootField(cls.BackingClrName);   // emitted as a local of the method
        }
    }

    /// <summary>What has the area of <paramref name="item"/>: the item, or, where it is a table of long elements, the group that holds nothing else, whose one area then holds every
    /// element. Beside other items a table keeps its elements as strings, because each of those items would become a view for the sake of the table.</summary>
    private static DataItem Filled(DataItem item)
    {
        while (item is { IsTable: true, Parent: { Children.Count: 1 } group } && RecordLayout.ExactByteWidth(item) >= LeastPositions) item = group;
        return item;
    }

    private static int Depth(DataItem item)
    {
        int depth = 0;
        for (var up = item.Parent; up is not null; up = up.Parent) depth++;
        return depth;
    }

    /// <summary>Whether <paramref name="item"/> is long enough (<see cref="LeastPositions"/>) and can be the one member of a class: characters of its element's own storage, in no class and itself no table, and not under a
    /// strongly-typed group, whose content is its leaves' values.</summary>
    private static bool CanHold(DataItem item) =>
        item is { Class: null, IsTable: false, IsCompilerTemp: false, IsBased: false }
        && item.Root.RootSection is EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.File
        && (item.IsGroup ? IsGroupOfCharacters(item) : IsCharacters(item))
        && RecordLayout.OccupiedBytes(item) >= LeastPositions && !StrongTypeModel.IsStronglyTyped(item);

    /// <summary>An elementary item whose value is its characters: alphanumeric, national, or boolean in usage display or national. The positions of a boolean item of usage bit are
    /// not characters of an area, and each read of the whole item would unpack them.</summary>
    private static bool IsCharacters(DataItem item) =>
        item is { IsElementary: true, IsDynamicLength: false, IsAnyLength: false, Pic: { Category: PicCategory.Alphanumeric, Usage: Usage.Display }
            or { Category: PicCategory.National, Usage: Usage.National } or { Category: PicCategory.Boolean, Usage: Usage.Display or Usage.National } };

    /// <summary>A group that is its characters whatever holds them: each elementary item under it is characters, or is in an area already with the entries that redefine it. A
    /// number held as its value is not taken into an area, where each reference to it would convert it.</summary>
    private static bool IsGroupOfCharacters(DataItem group) =>
        group is { IsAsIfElementary: false } && !RecordTree.HasOdoOnOrBeneath(group)
        && RecordTree.DescendantsOf(group).All(static d => !d.IsDynamicTable
            && (d.Class is null or { Tier: RedefinesTier.StringCanonical, IsCellBacked: false })
            && (d.IsGroup ? !d.IsAsIfElementary : d.Class is not null || IsCharacters(d)));
}
