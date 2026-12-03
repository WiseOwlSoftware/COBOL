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
/// table neither declares nor forwards to any of them. The second step built took the object-reference class facts out:
/// the §2023:11.8.4 GR2 implements closure and the one derivation of an operand that the SET table and the run-time
/// descriptions read are <see cref="ObjectReferenceFacts"/>'s, static as well. The group-tier step took the per-source-element working
/// state out: the entry store, the memoized §2023:8.4.6.4 REPOSITORY scopes and the §2023:8.3.2.2 censuses of every source element,
/// programs included, are <c>Binding.SourceElementScopes</c>'s, which the bind session makes before the table, so a
/// program reaches them without the OO table; and the §2023:12.3.8.3 SR6 / SR9 / SR16 specifier answers are
/// <see cref="RepositorySpecifierAnswers"/>'s, constructed over the table and that tier. The last step took the pass-1 build and its
/// structural screens out: <see cref="OoClassTableBuilder"/>, static, makes the table and appends to its lists through the table's
/// own adders.
/// </summary>
public sealed class OoClassTableDecompositionDriftTests
{
    private const BindingFlags Declared = BindingFlags.Instance | BindingFlags.Static | BindingFlags.Public
                                          | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    /// <summary>The members each extracted type (by full name) owns, by name; none may be declared on the table again.</summary>
    public static TheoryData<string, string[]> Extracted => new()
    {
        { "WiseOwl.Cobol.Compiler.Oo.OverrideResolver", ["ResolveOverrides", "MarkRoster", "ScreenInheritedPropertyNames", "NameMethodSlots"] },
        { "WiseOwl.Cobol.Compiler.Oo.ObjectReferenceFacts", ["ImplementsClosure", "SetOperand", "DescribedOperand", "SetOperands", "Facts"] },
        { "WiseOwl.Cobol.Compiler.Binding.SourceElementScopes",
            ["Entries", "RepositoryScopeFor", "RecordReferenceUse", "CensusOf", "SourceElementOf"] },
        { "WiseOwl.Cobol.Compiler.Oo.RepositorySpecifierAnswers",
            ["UnansweredClassSpecifier", "UnansweredInterfaceSpecifier", "DeferPropertySpecifier", "CheckPropertySpecifiers", "ClassHasProperty"] },
        { "WiseOwl.Cobol.Compiler.Oo.OoClassTableBuilder", ["Build", "ScreenInheritsNames"] },
    };

    [Theory]
    [MemberData(nameof(Extracted))]
    public void TheTable_DeclaresNoMemberOfAnExtractedConcern(string owner, string[] members)
    {
        var onTable = typeof(OoClassTable).GetMembers(Declared).Select(m => m.Name).ToHashSet(StringComparer.Ordinal);
        var back = members.Where(onTable.Contains).ToList();
        Assert.True(back.Count == 0, $"OoClassTable declares {string.Join(", ", back)}, which {owner} owns (kb/Work PB6234)");

        var type = typeof(OoClassTable).Assembly.GetType(owner, throwOnError: true)!;
        var declared = type.GetMembers(Declared).Select(m => m.Name).ToHashSet(StringComparer.Ordinal);
        Assert.All(members, m => Assert.Contains(m, declared));
    }

    [Theory]
    [InlineData(typeof(OverrideResolver))]
    [InlineData(typeof(ObjectReferenceFacts))]
    [InlineData(typeof(OoClassTableBuilder))]
    public void TheExtractedConcern_IsStatic_AndHoldsNoState(Type type)
    {
        Assert.True(type.IsAbstract && type.IsSealed, $"{type.Name} is a static class");
        Assert.Empty(type.GetFields(Declared));
    }
}
