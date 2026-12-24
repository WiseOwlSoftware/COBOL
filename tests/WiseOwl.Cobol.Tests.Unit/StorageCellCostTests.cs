// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A REFERENCE THROUGH A VIEW OF A STORAGE CELL COSTS THE VIEW, NEVER THE AREA (kb/Work PB9227). The cost is counted, not
/// timed: <see cref="StorageCell.AreaCopies"/> is how many times the cell copied its whole area, and storing into every element
/// of a table copies it once whatever the number of elements. The other tests hold the cell's window rules to the ones of the
/// string kernels (<see cref="CobolString.Window(string?, int, int)"/>, <see cref="CobolString.WindowInto"/> and their bit and
/// national twins), which a REDEFINES class's string field is read and stored by (ISO §2023:13.18.44.4 GR1).
/// </summary>
public sealed class StorageCellCostTests
{
    [Theory]
    [InlineData(1_000)]
    [InlineData(2_000)]
    [InlineData(4_000)]
    public void StoringEveryElement_CopiesTheAreaOnce_WhateverTheTablesSize(int elements)
    {
        var cell = new StorageCell(new string(' ', elements * 5));
        for (int i = 0; i < elements; i++)
        {
            cell.StoreWindow(i * 5 + 1, 5, "AB");
            Assert.Equal("AB   ", cell.Window(i * 5 + 1, 5));
        }
        Assert.Equal(1, cell.AreaCopies);
        for (int i = 0; i < elements; i++) cell.StoreBitWindow(i * 5 * 8, "0");
        for (int i = 0; i < elements; i++) cell.StoreNationalWindow(i * 5, 1, "N");
        for (int i = 0; i < elements; i++) CobolPtr.SlotWrite(cell, 0, ManagedPointer.Null);
        Assert.Equal(1, cell.AreaCopies);
        Assert.Equal("\0N   ", cell.Ref[^5..]);
        Assert.Same(cell.Ref, cell.Window(1, elements * 5));   // the whole area is composed once and kept until the next store
        Assert.Equal(2, cell.AreaCopies);
    }

    /// <summary>The table of a dynamic-capacity component's group store, and the area copies of the boundary, take the same path.</summary>
    [Fact]
    public void StoringAnArea_KeepsEveryOtherPosition_AndCopiesTheAreaOnce()
    {
        var cell = new StorageCell("0123456789");
        for (int i = 0; i < 4; i++) cell.StoreArea(i * 2, new StorageCell("ab"));
        Assert.Equal(1, cell.AreaCopies);
        Assert.Equal("abababab89", cell.Ref);
        Assert.Equal("b8", cell.CopyArea(7, 2).Ref);
    }

    /// <summary>The image taken out of a cell is a value (a MOVE's sender, a snapshot): a store made afterwards does not change it.</summary>
    [Fact]
    public void AnImageTakenBeforeAStore_KeepsItsContent()
    {
        var cell = new StorageCell("ABCDEF");
        string first = cell.Ref;
        cell.StoreWindow(3, 2, "xy");
        string second = cell.Ref;
        var copy = cell.CopyWhole();
        cell.StoreWindow(1, 1, "z");
        Assert.Equal(("ABCDEF", "ABxyEF", "ABxyEF", "zBxyEF"), (first, second, copy.Ref, cell.Ref));
        copy.StoreWindow(1, 6, "123456");
        copy.StoreWindow(6, 1, "!");
        Assert.Equal(("12345!", "zBxyEF"), (copy.Ref, cell.Ref));
    }

    /// <summary>Every position from two before the area to two past it, every length to the end and past it, and slices shorter, equal and
    /// longer than the window: a cell answers what the string kernels answer.</summary>
    [Fact]
    public void ACellsWindows_FollowTheRulesOfTheStringKernels()
    {
        const string area = "aBcDeFg";
        for (int at = -2; at <= area.Length + 2; at++)
            for (int length = -1; length <= area.Length + 2; length++)
            {
                Assert.Equal(CobolString.Window(area, at, length), new StorageCell(area).Window(at, length));
                Assert.Equal(CobolBits.ReadWindow(area, at, Math.Max(0, length)), new StorageCell(area).BitWindow(at, Math.Max(0, length)));
                Assert.Equal(NationalImage.ReadWindow(area, at, Math.Max(0, length)), new StorageCell(area).NationalWindow(at, Math.Max(0, length)));
                foreach (string? slice in new[] { null, "", "1", "1234", "1234567", "1234567890" })
                {
                    Assert.Equal(CobolString.WindowInto(area, at, length, slice), Stored(c => c.StoreWindow(at, length, slice)));
                    Assert.Equal(NationalImage.WriteWindow(area, at, Math.Max(0, length), slice ?? ""),
                        Stored(c => c.StoreNationalWindow(at, Math.Max(0, length), slice ?? "")));
                }
                foreach (string bits in new[] { "", "1", "01101", "101010101" })
                    Assert.Equal(CobolBits.WriteWindow(area, at, bits), Stored(c => c.StoreBitWindow(at, bits)));
            }

        static string Stored(Action<StorageCell> store)
        {
            var cell = new StorageCell(area);
            store(cell);
            return cell.Ref;
        }
    }
}
