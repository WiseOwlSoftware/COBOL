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
/// from the one walk, and no other source re-derives an offset by summing the siblings before an item.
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

    /// <summary>Structure: no compiler source but <c>RecordLayout.cs</c> walks an item's earlier siblings to its offset — a
    /// <c>foreach</c> over a parent's <c>Children</c> that stops at the item being placed.</summary>
    [Fact]
    public void NoSecondOffsetWalk_SumsTheSiblingsBeforeAnItem()
    {
        var walk = new Regex(@"foreach\s*\(\s*var\s+(\w+)\s+in\s+[\w.?!]+\.Children\s*\)\s*\{?\s*if\s*\(\s*(ReferenceEquals\(\s*\1\s*,[^)]*\)|\1\s*==\s*\w+)\s*\)\s*break",
            RegexOptions.CultureInvariant);
        string compiler = TestRepo.Src("WiseOwl.Cobol.Compiler");
        string layout = Path.Combine(compiler, "Binding", "Model", "RecordLayout.cs");
        var offenders = Directory.EnumerateFiles(compiler, "*.cs", SearchOption.AllDirectories)
            .Where(f => !string.Equals(Path.GetFullPath(f), Path.GetFullPath(layout), StringComparison.OrdinalIgnoreCase))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Where(f => walk.IsMatch(File.ReadAllText(f)))
            .Select(f => Path.GetRelativePath(compiler, f))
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

    private static DataItem Leaf(string name, string picture, int level = 5)
    {
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, new EditionContext(2023), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return new DataItem { Level = level, CobolName = name, ClrName = name, Pic = pic, PictureText = picture };
    }
}
