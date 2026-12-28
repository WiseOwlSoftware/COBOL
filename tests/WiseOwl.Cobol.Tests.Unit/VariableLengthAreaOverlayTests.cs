// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Tables;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A group formal occupies its argument's storage: it is laid over the area where its components are the area's, and is a view of it otherwise.
/// ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the activated runtime element operates as if the
/// formal parameter occupies the same storage area as the argument." A dynamic-length item and a dynamic-capacity table
/// are slots of the cell, numbered in storage order, so a description can share an area that holds them only when every
/// one of its components falls on the area's component of the same kind and extent
/// (<see cref="GroupCompatibility.LaysOver"/>); a compatible pair of another shape (§2023:8.5.1.12) takes a cell that finds each
/// position and component in the argument's (<see cref="StorageView"/>). <see cref="CobolArgAdapt.Area(CellPointer, bool, int, GroupAtom[], Func{StorageCell})"/>
/// is the one decision.
/// </summary>
public sealed class VariableLengthAreaOverlayTests
{
    private static GroupAtom Fx(int n) => new(GroupAtomKind.Fixed, n, n);

    private static readonly GroupAtom Dyn = new(GroupAtomKind.DynamicLength, 0, 0);

    private static GroupAtom DynTable(int element) => new(GroupAtomKind.DynamicTable, element, element, element, element);

    // 05 H X · 05 D X DYNAMIC LENGTH · 05 T X OCCURS DYNAMIC
    private static readonly GroupAtom[] HDT = [Fx(1), Dyn, DynTable(1)];

    [Fact]
    public void TheSameStorage_LaysOver_HoweverItsFixedMaterialIsDivided()
    {
        Assert.True(GroupCompatibility.LaysOver(HDT, HDT));
        // 05 A X(2) · 05 D … against 05 A1 X · 05 A2 X · 05 D …: one fixed run of two positions either way.
        Assert.True(GroupCompatibility.LaysOver([Fx(1), Fx(1), Dyn], [Fx(2), Dyn]));
    }

    [Fact]
    public void AShorterFixedTail_LaysOver_AndALongerOneDoesNot()
    {
        // LC = XX + dyn + XX over W = XX + dyn + X(4): LC describes W's first positions (§2023:8.5.1.12.2 constrains the
        // positions of the variable-length items only).
        Assert.True(GroupCompatibility.LaysOver([Fx(2), Dyn, Fx(2)], [Fx(2), Dyn, Fx(4)]));
        Assert.False(GroupCompatibility.LaysOver([Fx(2), Dyn, Fx(4)], [Fx(2), Dyn, Fx(2)]));
        // A formal that ends before the area's last component describes a prefix of it.
        Assert.True(GroupCompatibility.LaysOver([Fx(2), Dyn], [Fx(2), Dyn, Fx(4)]));
    }

    [Fact]
    public void AComponentOfAnotherKindOrPlace_DoesNotLayOver()
    {
        // A fixed table opposite a dynamic-capacity one corresponds (§2023:8.5.1.12.3) but is not the same storage.
        Assert.False(GroupCompatibility.LaysOver([Fx(1), Dyn, new(GroupAtomKind.Table, 3, 3, 1, 1)], HDT));
        // A dynamic-length item one position later.
        Assert.False(GroupCompatibility.LaysOver([Fx(2), Dyn], [Fx(1), Dyn, Fx(1)]));
        // Elements of another storage.
        Assert.False(GroupCompatibility.LaysOver([Fx(1), Dyn, DynTable(1) with { Element = [Fx(1)] }],
                                                 [Fx(1), Dyn, DynTable(1) with { Element = [Dyn, Fx(1)] }]));
    }

    [Fact]
    public void AnArgumentArea_IsTheFormals_LaidOverItOrAsAView()
    {
        var cell = new StorageCell { Ref = "0123H   89" };
        cell.SetDynAt(2, "content");
        cell.SeedDynTable(3, new CobolDynTable<StorageCell>(static () => new StorageCell("i"), 2, null, initialized: true));
        var area = new CellPointer(cell, 3) { DynBase = 2, Shape = HDT };
        Assert.Same(area, CobolArgAdapt.Area(area, present: true, 2, HDT, fresh: null));

        // Another shape, a fixed table of 4 opposite the dynamic-capacity one: a view that states the formal's shape. Occurrences 3 and 4 show the
        // element the table creates (§2023:8.5.1.9.5), and reading them creates nothing.
        var fixedTable = new GroupAtom[] { Fx(1), Dyn, new(GroupAtomKind.Table, 4, 4, 1, 1) };
        var view = CobolArgAdapt.Area(area, present: true, 5, fixedTable, static () => new StorageCell("     "));
        Assert.True(CobolArgAdapt.Aliased(area, view));
        Assert.Same(fixedTable, view.Shape);
        Assert.Equal(0, view.DynBase);
        var table = cell.DynTableAt(3, 0, 1);
        Assert.Equal("3iiii", view.Cell.Ref);
        Assert.Equal("content", view.Cell.DynAt(0));
        Assert.Equal(2, table.Capacity);

        // A store through either name is seen under the other, and one into occurrence 3 creates it (§2023:8.5.1.9.3).
        view.Cell.StoreWindow(4, 1, "z");
        view.Cell.SetDynAt(0, "new");
        cell.StoreWindow(4, 1, "h");
        Assert.Equal("hiizi", view.Cell.Ref);
        Assert.Equal("new", cell.DynAt(2));
        Assert.Equal(3, table.Capacity);

        // A variable-length formal and a plain area of fewer than its components' positions are not compatible: a cell of its own.
        var plain = new CellPointer(cell, 0);
        Assert.False(CobolArgAdapt.Aliased(plain, CobolArgAdapt.Area(plain, present: true, 2, HDT, static () => new StorageCell("  "))));
        // Two fixed-length descriptions share by width alone.
        Assert.Same(plain, CobolArgAdapt.Area(plain, present: true, 2, formalShape: null, fresh: null));
    }

    /// <summary>A reference moves the positions it names, not the group's, however large the table is.</summary>
    [Fact]
    public void AReferenceThroughAView_MovesOnlyItsOwnPositions()
    {
        long small = PositionsOfOneStore(1000), large = PositionsOfOneStore(4000);
        Assert.InRange(small, 1, 100);
        Assert.Equal(small, large);

        static long PositionsOfOneStore(int occurrences)
        {
            var cell = new StorageCell { Ref = "h " };
            cell.SeedDynTable(0, new CobolDynTable<StorageCell>(static () => new StorageCell("i"), occurrences, null, initialized: true));
            var area = new CellPointer(cell, 0) { Shape = [Fx(1), DynTable(1)] };
            var view = CobolArgAdapt.Area(area, present: true, occurrences + 1,
                [Fx(1), new(GroupAtomKind.Table, occurrences, occurrences, 1, 1)], fresh: null);
            long before = StorageView.PositionsMoved;
            view.Cell.StoreWindow(occurrences, 1, "z");
            Assert.Equal("z", cell.DynTableAt(0, 0, 1).RefSending(occurrences - 1).Ref);
            return StorageView.PositionsMoved - before;
        }
    }

    /// <summary>What a formal stores leaves the argument's table the one its own OCCURS clause describes: with its minimum capacity and the values its
    /// elements start with (ISO §2023:14.6.9.2, §2023:8.5.1.9.5).</summary>
    [Fact]
    public void AStoredTable_KeepsTheDescriptionOfTheReceivingOne()
    {
        var cell = new StorageCell { Ref = " " };
        cell.SeedDynTable(0, new CobolDynTable<StorageCell>(static () => new StorageCell("a"), 2, null, initialized: true));
        var source = new StorageCell { Ref = " " };
        source.SeedDynTable(0, new CobolDynTable<StorageCell>(static () => new StorageCell("x"), 1, null, initialized: true));
        cell.StoreArea(0, source, 0, 1);
        var table = cell.DynTableAt(0, 0, 1);
        Assert.Equal(2, table.Capacity);
        Assert.Equal("x", table.RefSending(1).Ref);
        Assert.Equal(" ", table.RefSending(2).Ref);
        table.RefReceiving(3);
        Assert.Equal("a", table.RefSending(3).Ref);
    }

    [Fact]
    public void AnOmittedArgument_TakesTheFormalsSeededCell()
    {
        var seeded = new StorageCell { Ref = "  " };
        var omitted = CobolArgAdapt.Area(null, present: false, 2, HDT, () => seeded);
        Assert.True(omitted.IsNull);
        Assert.Same(seeded, omitted.Cell);
    }

    [Fact]
    public void TheOrdinalBase_IsReadOffTheAreasPointer()
    {
        Assert.Equal(4, CobolPtr.DynBaseOf(new CellPointer(new StorageCell(), 0) { DynBase = 4 }));
        Assert.Equal(0, CobolPtr.DynBaseOf(ManagedPointer.Null));
    }
}
