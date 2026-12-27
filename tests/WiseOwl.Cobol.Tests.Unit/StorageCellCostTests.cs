// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A REFERENCE THROUGH A VIEW OF A STORAGE AREA COSTS THE VIEW, NEVER THE AREA. The cost is counted, not
/// timed: <see cref="CharacterArea.AreaCopies"/> is how many times the thread copied a whole area, and storing into every element
/// of a table, or into every slice of an item, copies it once whatever the number of elements. The other tests hold the area's rules to
/// the ones of the string kernels (<see cref="CobolString.Window(string?, int, int)"/>, <see cref="CobolString.WindowInto"/>,
/// <see cref="CobolString.RefMod"/>, <see cref="CobolString.SpliceInto"/> and their bit and national twins; ISO §2023:13.18.44.4 GR1,
/// §2023:8.4.3.3.4 GR5). A <see cref="StorageCell"/> holds a <see cref="CharacterArea"/>, so its tests are the area's.
/// </summary>
public sealed class StorageCellCostTests
{
    [Theory]
    [InlineData(1_000)]
    [InlineData(2_000)]
    [InlineData(4_000)]
    public void StoringEveryElement_CopiesTheAreaOnce_WhateverTheTablesSize(int elements)
    {
        long before = CharacterArea.AreaCopies;
        var cell = new StorageCell(new string(' ', elements * 5));
        for (int i = 0; i < elements; i++)
        {
            cell.StoreWindow(i * 5 + 1, 5, "AB");
            Assert.Equal("AB   ", cell.Window(i * 5 + 1, 5));
        }
        Assert.Equal(1, CharacterArea.AreaCopies - before);
        for (int i = 0; i < elements; i++) cell.StoreBitWindow(i * 5 * 8, "0");
        for (int i = 0; i < elements; i++) cell.StoreNationalWindow(i * 5, 1, "N");
        for (int i = 0; i < elements; i++) CobolPtr.SlotWrite(cell, 0, ManagedPointer.Null);
        Assert.Equal(1, CharacterArea.AreaCopies - before);
        Assert.Equal("\0N   ", cell.Ref[^5..]);
        Assert.Same(cell.Ref, cell.Window(1, elements * 5));   // the whole area is composed once and kept until the next store
        Assert.Equal(2, CharacterArea.AreaCopies - before);
    }

    /// <summary>The area of a class of REDEFINES entries and of an item stored into by reference modification: a loop over its views, and one over its slices, copy it once.</summary>
    [Theory]
    [InlineData(1_000)]
    [InlineData(2_000)]
    [InlineData(4_000)]
    public void StoringEveryViewAndSlice_OfAnArea_CopiesItOnce(int elements)
    {
        long before = CharacterArea.AreaCopies;
        var area = new CharacterArea(new string(' ', elements * 5));
        for (int i = 0; i < elements; i++)
        {
            area.StoreWindow(i * 5 + 1, 5, "AB");
            area.StoreSlice(1, elements * 5, Position(i * 5 + 4), Position(2), "XYZ", ' ', false, false);
            Assert.Equal("AB XY", area.Window(i * 5 + 1, 5));
            Assert.Equal("B XY", area.Slice(1, elements * 5, Position(i * 5 + 2), Position(4), false));
        }
        Assert.Equal(1, CharacterArea.AreaCopies - before);
        Assert.EndsWith("AB XYAB XY", area.Image);
        Assert.Same(area.Image, area.ToImage());
        Assert.Equal(2, CharacterArea.AreaCopies - before);
        string whole = new('w', elements * 5);
        area.StoreWindow(1, elements * 5, whole);
        Assert.Same(whole, area.Image);   // a store of the whole area keeps the string it is given
        Assert.Equal(2, CharacterArea.AreaCopies - before);
    }

    /// <summary>Every slice of a view, from two before it to two past it, with each length, sending and receiving, padded and repeated: the area answers what the string
    /// kernels answer of the view's characters, and raises where they raise (§2023:8.4.3.3.4 GR5c).</summary>
    [Fact]
    public void AnAreasSlices_FollowTheRulesOfTheStringKernels()
    {
        const string image = "0123456789";
        const int view = 3, width = 6;
        string item = image.Substring(view - 1, width);
        int raised = 0, answered = 0;
        foreach (bool zero in new[] { false, true })
            for (long leftmost = -2; leftmost <= width + 2; leftmost++)
                foreach (long length in (long[])[.. Enumerable.Range(-1, width + 4).Select(static n => (long)n), CobolString.OmittedRefModLength])
                {
                    Same(() => CobolString.RefMod(item, Position(leftmost), Position(length), zero),
                        () => new CharacterArea(image).Slice(view, width, Position(leftmost), Position(length), zero));
                    foreach (string? slice in new[] { null, "", "a", "abcd", "abcdefgh" })
                        foreach (bool repeat in new[] { false, true })
                            Same(() => image[..(view - 1)] + CobolString.SpliceInto(item, Position(leftmost), Position(length), slice, '*', zero, repeat) + image[(view - 1 + width)..],
                                () =>
                                {
                                    var area = new CharacterArea(image);
                                    area.StoreSlice(view, width, Position(leftmost), Position(length), slice, '*', zero, repeat);
                                    return area.Image;
                                });
                }
        Assert.True(raised > 0 && answered > 0, $"{raised} raised, {answered} answered");

        void Same(Func<string> kernel, Func<string> area)
        {
            string expected = Outcome(kernel);
            Assert.Equal(expected, Outcome(area));
        }

        string Outcome(Func<string> of)
        {
            try
            {
                string value = of();
                answered++;
                return "= " + value;
            }
            catch (Exception e)
            {
                raised++;
                return e.GetType().Name;
            }
        }
    }

    /// <summary>The default value is the area of an occurrence out of range: each view of it is empty, as the window of a null image is, and a store into one reaches nothing.</summary>
    [Fact]
    public void TheDefaultArea_HasNoPosition()
    {
        Assert.Equal("", default(CharacterArea).Window(1, 3));
        Assert.Equal("", default(CharacterArea).BitWindow(0, 3));
        Assert.Equal("", default(CharacterArea).NationalWindow(0, 1));
        Assert.Equal("", default(CharacterArea).ToImage());
        CharacterArea none = default;
        none.StoreWindow(1, 3, "abc");
        Assert.Equal("", none.Image);
    }

    private static Occurrence Position(long value) => (Occurrence)value;

    /// <summary>The table of a dynamic-capacity component's group store, and the area copies of the boundary, take the same path.</summary>
    [Fact]
    public void StoringAnArea_KeepsEveryOtherPosition_AndCopiesTheAreaOnce()
    {
        long before = CharacterArea.AreaCopies;
        var cell = new StorageCell("0123456789");
        for (int i = 0; i < 4; i++) cell.StoreArea(i * 2, new StorageCell("ab"));
        Assert.Equal(1, CharacterArea.AreaCopies - before);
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
    /// longer than the window: a cell answers what the string kernels answer, and refuses a window that takes a position past the end of its
    /// area (§2023:13.18.5.4 GR4), which the kernels, whose operand is no storage, cut off. A window from before the area is an occurrence out of range and takes none.</summary>
    [Fact]
    public void ACellsWindows_FollowTheRulesOfTheStringKernels()
    {
        const string area = "aBcDeFg";
        for (int at = -2; at <= area.Length + 2; at++)
            for (int length = -1; length <= area.Length + 2; length++)
            {
                int count = Math.Max(0, length);
                bool past = at >= 1 && at - 1 + length > area.Length, bitsPast = at >= 0 && at + count > 8 * area.Length, nationalPast = at >= 0 && at + 2 * count > area.Length;
                Same(past, () => CobolString.Window(area, at, length), () => new StorageCell(area).Window(at, length));
                Same(bitsPast, () => CobolBits.ReadWindow(area, at, count), () => new StorageCell(area).BitWindow(at, count));
                Same(nationalPast, () => NationalImage.ReadWindow(area, at, count), () => new StorageCell(area).NationalWindow(at, count));
                foreach (string? slice in new[] { null, "", "1", "1234", "1234567", "1234567890" })
                {
                    Same(past, () => CobolString.WindowInto(area, at, length, slice), () => Stored(c => c.StoreWindow(at, length, slice)));
                    Same(nationalPast, () => NationalWindowInto(area, at, count, slice ?? ""), () => Stored(c => c.StoreNationalWindow(at, count, slice ?? "")));
                }
                foreach (string bits in new[] { "", "1", "01101", "101010101" })
                    Assert.Equal(CobolBits.WriteWindow(area, at, bits), Stored(c => c.StoreBitWindow(at, bits)));
            }

        static void Same(bool past, Func<string> kernel, Func<string> cell)
        {
            if (past) Assert.Throws<CobolImplementorFatalException>(cell);
            else Assert.Equal(kernel(), cell());
        }

        static string NationalWindowInto(string image, int startByte, int positions, string value)
        {
            if (startByte < 0) return image;
            char[] stored = image.ToCharArray();
            NationalImage.StoreWindow(stored, startByte, positions, value);
            return new string(stored);
        }

        static string Stored(Action<StorageCell> store)
        {
            var cell = new StorageCell(area);
            store(cell);
            return cell.Ref;
        }
    }
}
