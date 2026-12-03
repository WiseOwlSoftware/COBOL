// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler.Oo;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE CLASS TABLE HOLDS THE GROUP'S LISTS; EACH CONCERN BUILT OVER IT IS A TYPE OF ITS OWN (kb/Work PB6234;
/// DESIGN-architecture-review §8.3 (13)). <see cref="OoClassTable"/> held five concerns with state of their own. Step 1 took the
/// override resolution out: the OVERRIDE / FINAL marking (§2023:11.7.3), the §2023:13.18.42.3 SR4 property-name screen and the
/// C# method-slot naming are <see cref="OverrideResolver"/>'s, a static type over the built table that holds no state, and the
/// table neither declares nor forwards to any of them. A later step adds its type's row here.
/// </summary>
public sealed class OoClassTableDecompositionDriftTests
{
    private const BindingFlags Declared = BindingFlags.Instance | BindingFlags.Static | BindingFlags.Public
                                          | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    /// <summary>The members each extracted type owns, by name; none may be declared on the table again.</summary>
    public static TheoryData<string, string[]> Extracted => new()
    {
        { nameof(OverrideResolver), ["ResolveOverrides", "MarkRoster", "ScreenInheritedPropertyNames", "NameMethodSlots"] },
    };

    [Theory]
    [MemberData(nameof(Extracted))]
    public void TheTable_DeclaresNoMemberOfAnExtractedConcern(string owner, string[] members)
    {
        var onTable = typeof(OoClassTable).GetMembers(Declared).Select(m => m.Name).ToHashSet(StringComparer.Ordinal);
        var back = members.Where(onTable.Contains).ToList();
        Assert.True(back.Count == 0, $"OoClassTable declares {string.Join(", ", back)}, which {owner} owns (kb/Work PB6234)");

        var type = typeof(OoClassTable).Assembly.GetType($"WiseOwl.Cobol.Compiler.Oo.{owner}", throwOnError: true)!;
        var declared = type.GetMembers(Declared).Select(m => m.Name).ToHashSet(StringComparer.Ordinal);
        Assert.All(members, m => Assert.Contains(m, declared));
    }

    [Fact]
    public void TheOverrideResolver_IsStatic_AndHoldsNoState()
    {
        Assert.True(typeof(OverrideResolver).IsAbstract && typeof(OverrideResolver).IsSealed, "OverrideResolver is a static class");
        Assert.Empty(typeof(OverrideResolver).GetFields(Declared));
    }
}
