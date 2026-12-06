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
/// ⛔ "THE SUBORDINATES THAT OCCUPY STORAGE" IS DECIDED ONCE (kb/Work PB6659). A REDEFINES entry overlays its target and adds no
/// storage (§2023:13.18.44.4 GR1), and every walk over a group's storage skips it. The filter was a lambda written about forty times,
/// in two spellings: most read the written clause (<c>RedefinesTargetName</c>), one read the linked target (<c>RedefinesTarget</c>),
/// and the two differ before the REDEFINES pass links the target. <see cref="DataItem.StorageChildren"/> is the one answer, decided on
/// the written clause; no compiler source filters a group's <c>Children</c> by either property in a query of its own.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class StorageChildrenDriftTests
{
    /// <summary>A LINQ query over <c>Children</c> whose lambda tests its parameter's REDEFINES clause. The lambda is the first call's own:
    /// a query over a chain that first narrows the list (the siblings after an entry, <c>OdoResolvePass</c>'s §2023:13.18.38.3 SR22 test)
    /// asks of other entries than a group's children.</summary>
    private static readonly Regex Query = new(
        @"\.Children\s*\.\s*(?:Where|Any|All|Count|First|FirstOrDefault|Select|TakeWhile|SkipWhile|Sum)\(\s*(\w+)\s*=>(?:(?!\)\s*\.\s*\w+\()[^;])*?\b\1\.RedefinesTarget(?:Name)?\s+is\s+(?:not\s+)?null",
        RegexOptions.CultureInvariant | RegexOptions.Singleline);

    /// <summary>A <c>foreach</c> over <c>Children</c> whose first statement skips a redefiner.</summary>
    private static readonly Regex Skip = new(
        @"foreach\s*\(\s*var\s+(\w+)\s+in\s+[\w.?!]+\.Children\s*\)\s*\{?\s*if\s*\(\s*\1\.RedefinesTarget(?:Name)?\s+is\s+not\s+null",
        RegexOptions.CultureInvariant);

    private static bool Bans(string code) => Query.IsMatch(code) || Skip.IsMatch(code);

    /// <summary>Behaviour: a written REDEFINES is no storage child before its target is linked as after; an entry whose REDEFINES
    /// was demoted (its name cleared, kb/Work PB93) is one.</summary>
    [Fact]
    public void ARedefiner_IsNoStorageChild_LinkedOrNot()
    {
        var group = new DataItem { Level = 1, CobolName = "G", ClrName = "G" };
        var a = Leaf("A", "X(4)");
        var b = Leaf("B", "9(4)");
        b.RedefinesTargetName = "A";                  // written, not yet linked: the phase a binder may ask in
        var c = Leaf("C", "X(2)");
        var d = Leaf("D", "X(2)");
        d.RedefinesTargetName = "NOWHERE";
        d.RedefinesTargetName = null;                 // an unresolved REDEFINES demoted to an ordinary entry
        foreach (var child in new[] { a, b, c, d })
        {
            child.Parent = group;
            group.AddMember(child);
        }

        Assert.Equal([a, c, d], group.StorageChildren);
        b.SetRedefinition(a, RedefinitionKind.Clause);
        Assert.Equal([a, c, d], group.StorageChildren);
        Assert.Equal(8, RecordLayout.ExactByteWidth(group));
    }

    /// <summary>Structure: no compiler source filters a <c>Children</c> list by <c>RedefinesTarget</c> or <c>RedefinesTargetName</c>
    /// in a LINQ query or a <c>foreach</c> that skips the redefiner; it reads <see cref="DataItem.StorageChildren"/>. An index loop that
    /// looks past the redefiners after an entry (the overlay maximum, the bit-run tail) walks <c>Children</c> by position and is not
    /// this filter.</summary>
    [Fact]
    public void NoSourceRefilters_ChildrenByItsRedefinesClause()
    {
        string compiler = TestRepo.Src("WiseOwl.Cobol.Compiler");
        var offenders = new[] { compiler, TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") }.SelectMany(d => Directory.EnumerateFiles(d, "*.cs", SearchOption.AllDirectories))
            .Where(f => !f.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .Where(f => Bans(File.ReadAllText(f)))
            .Select(f => Path.GetRelativePath(TestRepo.Src(), f))
            .ToList();
        Assert.True(offenders.Count == 0,
            "a group's storage children are re-filtered by the REDEFINES clause outside DataItem.StorageChildren (kb/Work PB6659):\n  "
            + string.Join("\n  ", offenders));
    }

    /// <summary>The structure check fires on each shape it bans (a check that never fires is no check).</summary>
    [Theory]
    [InlineData("foreach (var c in g.Children.Where(c => c.RedefinesTargetName is null)) { }")]
    [InlineData("bool any = g.Children.Any(c => c.RedefinesTarget is null\n    && c.IsGroup);")]
    [InlineData("foreach (var c in g.Children)\n{\n    if (c.RedefinesTargetName is not null) continue;\n}")]
    public void TheStructureCheck_FiresOnEachBannedShape(string code) => Assert.True(Bans(code));

    /// <summary>A query over the entries after one sibling is no storage-children filter, and the check stays quiet on it.</summary>
    [Fact]
    public void TheStructureCheck_IsQuietOnTheSiblingsAfterAnEntry() =>
        Assert.False(Bans("parent.Children.SkipWhile(s => !ReferenceEquals(s, n)).Skip(1).Any(s => s.RedefinesTargetName is null)"));

    private static DataItem Leaf(string name, string picture)
    {
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, new EditionContext(2023), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return new DataItem { Level = 5, CobolName = name, ClrName = name, Pic = pic, PictureText = picture };
    }
}
