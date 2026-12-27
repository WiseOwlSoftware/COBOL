// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A part of a bit view is read and stored where it stands, and costs the part (ISO §2023:8.4.3.3.4 GR5: a slice is a subset of its item). Each operation on an area is held to
/// what the string kernels answer of the view's boolean positions, from every bit of a byte an item can start at, and the bits outside the view keep their values
/// (§2023:8.5.1.6.3: items share a byte).
/// </summary>
public sealed class BitPartsTests
{
    private static string Bits(int count, int seed) => string.Concat(Enumerable.Range(0, count).Select(i => (i * i + seed * (i / 3)) % 5 < 2 ? '1' : '0'));

    private static Occurrence Position(long value) => (Occurrence)value;

    [Fact]
    public void TheCodec_IsItsOneBitRule_AtEveryLengthAndAlignment()
    {
        string image = CobolBits.Pack(Bits(120, 7));
        for (int start = 0; start < 20; start++)
            for (int count = 0; count < 130; count++)
                Assert.Equal(string.Concat(Enumerable.Range(start, count).Select(p => CobolBits.ReadWindow(image, p, 1))), CobolBits.ReadWindow(image, start, count));
    }

    [Theory]
    [InlineData(false, false)]
    [InlineData(false, true)]
    [InlineData(true, false)]
    [InlineData(true, true)]
    public void ASlice_IsTheStringKernelsSliceOfTheView_AndNoOtherBitChanges(bool ofACell, bool repeat)
    {
        const int Positions = 90;
        for (int view = 0; view < 10; view++)
            foreach (var (leftmost, length) in new[] { (1, 1), (1, 90), (8, 9), (17, 40), (90, 1), (33, 3) })
            {
                string all = Bits(112, view), image = CobolBits.Pack(all), item = all.Substring(view, Positions);
                var area = new CharacterArea(image);
                var cell = new StorageCell(image);
                Assert.Equal(CobolString.RefMod(item, Position(leftmost), Position(length), false),
                    ofACell ? cell.BitSlice(view, Positions, Position(leftmost), Position(length), false) : area.BitSlice(view, Positions, Position(leftmost), Position(length), false));
                if (ofACell) cell.StoreBitSlice(view, Positions, Position(leftmost), Position(length), "101", '0', false, repeat);
                else area.StoreBitSlice(view, Positions, Position(leftmost), Position(length), "101", '0', false, repeat);
                string stored = CobolString.SpliceInto(item, Position(leftmost), Position(length), "101", '0', false, repeat);
                Assert.Equal(all[..view] + stored + all[(view + Positions)..], CobolBits.Unpack(ofACell ? cell.Window(1, image.Length) : area.Image, all.Length));
            }
    }

    [Fact]
    public void AStoreOfOneBit_AllocatesNothing_WhateverTheLengthOfTheItem()
    {
        var area = new CharacterArea(new string('\0', 100_000));
        area.StoreBitSlice(0, 800_000, Position(5), Position(1), "1", '0', false, false);
        long before = GC.GetAllocatedBytesForCurrentThread();
        for (int i = 1; i <= 1000; i++) area.StoreBitSlice(0, 800_000, Position(i * 700), Position(1), "1", '0', false, false);
        Assert.Equal(0, GC.GetAllocatedBytesForCurrentThread() - before);
    }
}
