// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ "THE SUBORDINATES THAT OCCUPY STORAGE" IS DECIDED ONCE. A REDEFINES entry overlays its target and adds no
/// storage (§2023:13.18.44.4 GR1), and every walk over a group's storage skips it. The filter was a lambda written about forty times,
/// in two spellings: most read the written clause (<c>RedefinesTargetName</c>), one read the linked target (<c>RedefinesTarget</c>),
/// and the two differ before the REDEFINES pass links the target. <see cref="DataItem.StorageChildren"/> is the one answer, decided on
/// the written clause; no compiler source filters a group's <c>Children</c> by either property in a query of its own.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class StorageChildrenDriftTests
{
    /// <summary>Behaviour: a written REDEFINES is no storage child before its target is linked as after; an entry whose REDEFINES
    /// was demoted (its name cleared) is one.</summary>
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

    private static DataItem Leaf(string name, string picture)
    {
        var pic = PictureAnalyzer.Analyze(picture, Usage.Display, new EditionContext(2023), $"data item '{name}'",
            currencies: new Dictionary<char, CurrencyDefinition>(), decimalPointIsComma: false);
        Assert.False(pic.IsRecovery, $"PIC {picture} did not analyze");
        return new DataItem { Level = 5, CobolName = name, ClrName = name, Pic = pic, PictureText = picture };
    }
}
