// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ AN ITEM'S OFFSET IN ITS RECORD IS WALKED ONCE (kb/Work PB6667). <c>RecordLayout</c>'s one offset walk
/// (<c>WalkEveryIndexOne</c>) places every item of a record: a redefiner at its target's offset (§2023:13.18.44.4 GR1), every other
/// child after the <c>ExactPhysicalAdvance</c> of the children before it. The RENAMES tiler of <c>ResolveRedefinesPass</c> kept a
/// second walk, a local <c>Offset</c> that summed the earlier siblings' bytes, beside the one its comment said it used, so the
/// next layout rule would have had to be written into both. The tiler (<c>RenamesWindowTiler</c>) now reads the record's offsets
/// from the one walk, and no other source re-derives an offset by summing the siblings before an item. The standard-data-format
/// layout (<c>ItemLength.StandardLayout</c>) kept a third, a running offset advanced by each storage child's <c>OccupiedBytes</c>
/// (kb/Work PB6685); it reads the walk rooted at the group (<c>RecordLayout.OffsetsInGroupWithEveryIndexOne</c>).
/// </summary>
[Trait("Sweep", "tree")]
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
        foreach (var item in DataItem.SelfAndDescendantsOf(record))
            Assert.Equal(RecordLayout.OffsetInRootWithEveryIndexOne(item), offsets[item]);
        Assert.Equal(0, offsets[b]);
        Assert.Equal(4, offsets[table]);
        Assert.Equal(6, offsets[t2]);
        Assert.Equal(4 + 3 * 7, offsets[c]);
    }

    /// <summary>Behaviour (kb/Work PB6686): the per-record memo a many-item caller reads gives the one-item answer for every item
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
        foreach (var item in DataItem.SelfAndDescendantsOf(first).Concat(DataItem.SelfAndDescendantsOf(second)).Append(alias).Append(dangling))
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

    /// <summary>Structure: no compiler source but <c>RecordLayout.cs</c> walks an item's earlier siblings to its offset — a
    /// <c>foreach</c> over a parent's <c>Children</c> that stops at the item being placed, or a running offset advanced by each
    /// child's <c>OccupiedBytes</c> (kb/Work PB6685).</summary>
    [Fact]
    public void NoSecondOffsetWalk_SumsTheSiblingsBeforeAnItem()
    {
        var walk = new Regex(@"foreach\s*\(\s*var\s+(\w+)\s+in\s+[\w.?!]+\.Children\s*\)\s*\{?\s*if\s*\(\s*(ReferenceEquals\(\s*\1\s*,[^)]*\)|\1\s*==\s*\w+)\s*\)\s*break",
            RegexOptions.CultureInvariant);
        var advance = new Regex(@"\b(\w+)\s*(?:\+=[^;]*|=[^;]*\b(?:Plus|Advance)\(\s*\1\s*,[^;]*)\bOccupiedBytes\(", RegexOptions.CultureInvariant);
        Assert.Matches(advance, "offset = RecordLayout.ItemSize(RecordLayout.Plus(offset, RecordLayout.OccupiedBytes(child)));");
        Assert.Matches(advance, "at += RecordLayout.OccupiedBytes(c);");
        string compiler = TestRepo.Src("WiseOwl.Cobol.Compiler");
        string layout = Path.Combine(compiler, "Binding", "Model", "RecordLayout.cs");
        var offenders = new[] { compiler, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !string.Equals(Path.GetFullPath(f), Path.GetFullPath(layout), StringComparison.OrdinalIgnoreCase))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Where(f => File.ReadAllText(f) is var text && (walk.IsMatch(text) || advance.IsMatch(text)))
            .Select(f => Path.GetRelativePath(TestRepo.Src(), f))
            .ToList();
        Assert.True(offenders.Count == 0,
            "an item's offset is re-derived by summing its earlier siblings outside RecordLayout's one offset walk (kb/Work PB6667):\n  "
            + string.Join("\n  ", offenders));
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
        var pic = PictureAnalyzer.Analyze(picture, usage, new EditionContext(2023), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return new DataItem { Level = level, CobolName = name, ClrName = name, Pic = pic, PictureText = picture };
    }
}
