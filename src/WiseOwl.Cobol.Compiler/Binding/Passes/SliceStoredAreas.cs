// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// ⛔ A LONG ITEM A STATEMENT STORES INTO BY REFERENCE MODIFICATION IS HELD IN A CHARACTER AREA. Its slice is a subset of the item (ISO §2023:8.4.3.3.4 GR5), so the store reaches
/// the slice's positions and no other: in an area it costs the slice (<c>CharacterArea.StoreSlice</c>), where in a string field it would cost a copy of the item, and a loop
/// that fills a long item part by part would be quadratic in its length. The area is the one form of storage several descriptions share
/// (<see cref="RedefinesTier.StringCanonical"/>); here one description has it to itself, a class whose only member is the item.
/// <para>The form changes no result of the program, so an item it does not reach (<see cref="CanHold"/>) is stored into through a copy and differs in time alone.</para>
/// </summary>
internal static class SliceStoredAreas
{
    /// <summary>The fewest positions of an item that is held in an area for its slices' sake. Below it a copy of the item costs no more than the area's own bookkeeping: measured
    /// at 1 to 100,000 positions, an area is up to 17 % slower on an item of 64 positions or fewer that is also moved as a whole, and at 100 or more it is never over 5 % slower.</summary>
    internal const int LeastPositions = 100;

    /// <summary>Give <paramref name="item"/>, which <paramref name="data"/>'s source element declares, an area of its own when it can have one.</summary>
    public static void Claim(DataBinder data, DataItem item)
    {
        if (!CanHold(item)) return;
        var cls = new RedefinesClass { Canonical = item };
        cls.Members.Add(item);
        cls.Classify(RedefinesTier.StringCanonical, RecordLayout.OccupiedBytes(item), rejectReason: null);
        DataBinder.AssignClassOffsets(item, 0, cls);
        if (item.ActivationLocal is not null) data.Linkage.SuppressRootField(cls.BackingClrName);   // emitted as a local of the method
    }

    /// <summary>Whether <paramref name="item"/> is long enough (<see cref="LeastPositions"/>) and can be the one member of a class: characters of its element's own storage, in no class and itself no table, and not under a
    /// strongly-typed group, whose content is its leaves' values.</summary>
    private static bool CanHold(DataItem item) =>
        item is { IsElementary: true, Class: null, IsTable: false, IsDynamicLength: false, IsAnyLength: false, IsCompilerTemp: false, IsBased: false,
            Pic: { Category: PicCategory.Alphanumeric, Usage: Usage.Display } }
        && item.Root.RootSection is EntrySection.WorkingStorage or EntrySection.LocalStorage or EntrySection.File
        && RecordLayout.OccupiedBytes(item) >= LeastPositions && !StrongTypeModel.IsStronglyTyped(item);
}
