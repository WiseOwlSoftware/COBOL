// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ AN ITEM'S OFFSET IN ITS RECORD IS WALKED ONCE. <c>RecordLayout</c>'s one offset walk
/// (<c>WalkEveryIndexOne</c>) places every item of a record: a redefiner at its target's offset (§2023:13.18.44.4 GR1), every other
/// child after the <c>ExactPhysicalAdvance</c> of the children before it. The RENAMES tiler of <c>ResolveRedefinesPass</c> kept a
/// second walk, a local <c>Offset</c> that summed the earlier siblings' bytes, beside the one its comment said it used, so the
/// next layout rule would have had to be written into both. The tiler (<c>RenamesWindowTiler</c>) now reads the record's offsets
/// from the one walk, and no other source re-derives an offset by summing the siblings before an item. The standard-data-format
/// layout (<c>ItemLength.StandardLayout</c>) kept a third, a running offset advanced by each storage child's <c>OccupiedBytes</c>;
/// it reads the walk rooted at the group (<c>RecordLayout.OffsetsInGroupWithEveryIndexOne</c>).
/// </summary>
public sealed class RecordOffsetWalkDriftTests
{
    /// <summary>Behaviour: the whole-record answer and the one-item answer are the same walk, item by item: a redefiner sits at
    /// its target, a table's subordinate at its first occurrence, a group after its redefined sibling's storage.</summary>
    [Fact]
    public void EveryItemsOffset_IsTheOneItemAnswer()
    {
        var record = new DataItem { Level = 1, CobolName = "R", ClrName = "R" };
        var a = Leaf("A", "X(4)");
        var b = Leaf("B", "9(3)");
        b.RedefinesTargetName = "A";
        b.SetRedefinition(a, RedefinitionKind.Clause);
        var table = new DataItem { Level = 5, CobolName = "T", ClrName = "T", Occurs = 3 };
        var t1 = Leaf("T1", "X(2)", level: 10);
        var t2 = Leaf("T2", "9(5)", level: 10);
        Adopt(table, t1, t2);
        var c = Leaf("C", "X(6)");
        Adopt(record, a, b, table, c);

        var offsets = RecordLayout.OffsetsInRootWithEveryIndexOne(record);
        foreach (var item in RecordTree.SelfAndDescendantsOf(record))
            Assert.Equal(RecordLayout.OffsetInRootWithEveryIndexOne(item), offsets[item]);
        Assert.Equal(0, offsets[b]);
        Assert.Equal(4, offsets[table]);
        Assert.Equal(6, offsets[t2]);
        Assert.Equal(4 + 3 * 7, offsets[c]);
    }

    /// <summary>Behaviour: bit items of one level share bytes (§2023:8.5.1.6.3), so what follows them sits after their bits and not after a
    /// byte for each: <c>PIC 1(4)</c> twice is one byte, <c>PIC 1 OCCURS 8</c> another, and the four 4-bit occurrences that redefine
    /// two characters are the two characters (§2023:13.18.44.4 GR1).</summary>
    [Fact]
    public void AnItemAfterBitItems_SitsAfterTheirBits()
    {
        var record = new DataItem { Level = 1, CobolName = "R", ClrName = "R" };
        var b1 = Bits("B1", 4);
        var b2 = Bits("B2", 4);
        var table = Bits("BT", 1, occurs: 8);
        var key = Leaf("K", "X(2)");
        var view = Bits("V", 4, occurs: 4);
        view.RedefinesTargetName = "K";
        view.SetRedefinition(key, RedefinitionKind.Clause);
        var last = Leaf("Z", "X(1)");
        Adopt(record, b1, b2, table, key, view, last);

        var offsets = RecordLayout.OffsetsInRootWithEveryIndexOne(record);
        Assert.Equal(0, offsets[b2]);
        Assert.Equal(1, offsets[table]);
        Assert.Equal(2, offsets[key]);
        Assert.Equal(2, offsets[view]);
        Assert.Equal(4, offsets[last]);
        Assert.Equal(16, RecordLayout.OccupiedBits(view));
        Assert.Equal(2, RecordLayout.OccupiedBytes(view));
        Assert.Equal(5, RecordLayout.PhysicalWidth(record));
    }

    private static DataItem Bits(string name, int length, int? occurs = null) => new()
    {
        Level = 5, CobolName = name, ClrName = name, Occurs = occurs,
        Pic = new PicInfo(PicCategory.Boolean, Usage.Bit, Length: length, Digits: 0, Scale: 0, Signed: false),
    };

    /// <summary>Behaviour: a RENAMES area is tiled in bits. <c>PIC 1(4)</c>, <c>PIC 1(8) OCCURS 3</c> across the byte boundaries and a character
    /// item are 28 bits, 4 bits of filler that no part describes (§2023:8.5.1.6.3), and 8 bits: 5 whole bytes. A record with no bit item
    /// has no such filler, and a character item cut by the area's end is a part of itself.</summary>
    [Fact]
    public void ARenamesArea_IsTiledInBits()
    {
        var record = new DataItem { Level = 1, CobolName = "R", ClrName = "R" };
        var a = Bits("A", 4);
        var b = Bits("B", 8, occurs: 3);
        var d = Leaf("D", "X(2)");
        Adopt(record, a, b, d);
        var tiler = new RenamesWindowTiler(record);
        Assert.Equal((0L, 3L), tiler.ExtentOf(a));
        Assert.Equal((4L, 27L), tiler.ExtentOf(b));
        Assert.Equal((32L, 47L), tiler.ExtentOf(d));

        var span = new List<RenamesSpanPart>();
        Assert.True(tiler.Tile(0, 39, span));
        Assert.Equal([a, b, d], span.Select(p => p.Leaf));
        Assert.Equal([0L, 4L, 32L], span.Select(p => p.At));
        Assert.Equal([4L, 24L, 8L], span.Select(p => p.LengthBits));
        Assert.Equal([true, true, false], span.Select(p => p.IsWhole));
        Assert.Equal((1, 1, true), (span[2].StartByte, span[2].LengthBytes, span[2].IsPartial));
    }

    /// <summary>Behaviour: the per-record memo a many-item caller reads gives the one-item answer for every item
    /// of two records, a level-66 alias (placed at data-name-2, §2023:13.18.45.4 GR1) and an alias whose data-name-2 is unresolved
    /// (no place) included, walking each record once.</summary>
    [Fact]
    public void TheRecordMemo_IsTheOneItemAnswer()
    {
        var first = new DataItem { Level = 1, CobolName = "R", ClrName = "R" };
        var a = Leaf("A", "X(4)");
        var b = Leaf("B", "9(3)");
        Adopt(first, a, b);
        var alias = new DataItem { Level = 66, CobolName = "AL", ClrName = "AL", Parent = first,
            Renames = new RenamesInfo { FromOperand = new WrittenDataName("B"), From = b } };
        var dangling = new DataItem { Level = 66, CobolName = "DG", ClrName = "DG", Parent = first,
            Renames = new RenamesInfo { FromOperand = new WrittenDataName("Q") } };
        var second = new DataItem { Level = 1, CobolName = "S", ClrName = "S" };
        var c = Leaf("C", "X(6)");
        var d = Leaf("D", "X(2)");
        Adopt(second, c, d);

        var memo = new RecordOffsets();
        foreach (var item in RecordTree.SelfAndDescendantsOf(first).Concat(RecordTree.SelfAndDescendantsOf(second)).Append(alias).Append(dangling))
            Assert.Equal(RecordLayout.OffsetInRootWithEveryIndexOne(item), memo.OffsetInRootWithEveryIndexOne(item));
        Assert.Equal(4, memo.OffsetInRootWithEveryIndexOne(alias));
        Assert.Null(memo.OffsetInRootWithEveryIndexOne(dangling));
        Assert.Equal(6, memo.OffsetInRootWithEveryIndexOne(d));
    }

    /// <summary>Behaviour: the whole-record walk is asked of a record; a subordinate item is refused loudly rather than
    /// measured from the wrong origin.</summary>
    [Fact]
    public void TheWholeRecordWalk_RefusesASubordinate()
    {
        var record = new DataItem { Level = 1, CobolName = "R", ClrName = "R" };
        var a = Leaf("A", "X(4)");
        Adopt(record, a);
        Assert.Throws<InvalidOperationException>(() => RecordLayout.OffsetsInRootWithEveryIndexOne(a));
    }

    /// <summary>Behaviour: the standard-data-format layout places each part where the one walk does, measured from one occurrence of
    /// its enclosing group: a redefiner is no part and moves nothing, a table group's members sit inside its first occurrence, and the
    /// entry after the table follows all its occurrences.</summary>
    [Fact]
    public void TheStandardDataLayout_PlacesEachPartWhereTheWalkDoes()
    {
        var record = new DataItem { Level = 1, CobolName = "R", ClrName = "R" };
        var a = Leaf("A", "X(2)");
        var b = Leaf("B", "9(4)", usage: Usage.Binary);
        var br = Leaf("BR", "X(2)");
        br.RedefinesTargetName = "B";
        br.SetRedefinition(b, RedefinitionKind.Clause);
        var table = new DataItem { Level = 5, CobolName = "T", ClrName = "T", Occurs = 2 };
        var t1 = Leaf("T1", "9(3)", level: 10, usage: Usage.Packed);
        var t2 = Leaf("T2", "X(1)", level: 10);
        Adopt(table, t1, t2);
        var c = Leaf("C", "X(3)");
        Adopt(record, a, b, br, table, c);

        var parts = ItemLength.StandardLayout(record);
        Assert.NotNull(parts);
        var offsets = RecordLayout.OffsetsInRootWithEveryIndexOne(record);
        Assert.Equal([offsets[a], offsets[b], offsets[table], offsets[c]], parts.Select(p => p.Offset));
        Assert.Equal(b, parts[1].Converted);
        Assert.Equal(2, parts[2].Count);
        Assert.Equal([offsets[t1] - offsets[table], offsets[t2] - offsets[table]], parts[2].Members!.Select(p => p.Offset));
        Assert.Equal(offsets[table] + 2 * table.ByteWidth, offsets[c]);
        Assert.Equal(RecordLayout.OffsetsInGroupWithEveryIndexOne(table)[t2], offsets[t2] - offsets[table]);
    }

    private static void Adopt(DataItem group, params DataItem[] children)
    {
        foreach (var child in children)
        {
            child.Parent = group;
            group.AddMember(child);
        }
    }

    private static DataItem Leaf(string name, string picture, int level = 5, Usage usage = Usage.Display)
    {
        var pic = PictureAnalyzer.Analyze(picture, usage, new EditionContext(EditionInfo.Of(2023)), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return new DataItem { Level = level, CobolName = name, ClrName = name, Pic = pic, PictureText = picture };
    }
}
