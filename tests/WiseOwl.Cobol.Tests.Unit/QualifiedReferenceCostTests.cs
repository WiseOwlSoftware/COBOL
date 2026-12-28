// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What a qualified reference reads when many groups declare the name: the declarations are read once for the element and not once for each reference, and what is
/// asked of a reference is asked of the declarations its rarest qualifier is above. The measure is the count of declarations read and answered, never a time.</summary>
public sealed class QualifiedReferenceCostTests
{
    private const int Groups = 500;

    /// <summary>The chains of an element that has no file and no communication description.</summary>
    private static QualifierChains Chains() => new(new CommunicationNames(null!, null!), new FileNames(null!, null!, new Compiler.Binding.InheritedGlobals(new Compiler.Binding.Model.Containment()), null!));

    private static DataItem Item(string name, DataItem? parent) => new() { Level = parent is null ? 1 : parent.Level + 5, CobolName = name, ClrName = name, Parent = parent };

    private static string Group(int number) => "G" + number.ToString(CultureInfo.InvariantCulture);

    /// <summary><c>01 ALL-OF.</c>, and under it the groups G0, G1 and so on, each with one <c>NM</c>, under <c>IN-G</c> when the group is even.</summary>
    private static List<DataItem> Names()
    {
        var root = Item("ALL-OF", null);
        return [.. Enumerable.Range(0, Groups).Select(i => Item("NM", i % 2 == 0 ? Item("IN-G", Item(Group(i), root)) : Item(Group(i), root)))];
    }

    [Fact]
    public void ManyReferences_ReadTheDeclarationsOnce()
    {
        var (chains, names) = (Chains(), Names());
        int read = 0, answered = 0;
        for (int i = 0; i < Groups; i++)
            answered += chains.Under(names, [Group(i), "ALL-OF"], item => { read++; return item.Parent; }).Count();
        Assert.Equal((Groups, Groups), (read, answered));
    }

    /// <summary>§2023:8.4.2.2.3 SR4: the qualifiers are the names of successively more inclusive levels, and a level between two of them need not be written.</summary>
    [Theory]
    [InlineData("G8", 8)]
    [InlineData("g8", 8)]
    [InlineData("IN-G G8", 8)]
    [InlineData("IN-G G8 ALL-OF", 8)]
    [InlineData("G9 ALL-OF", 9)]
    [InlineData("G8 IN-G", null)]      // not the order of the levels
    [InlineData("IN-G G9", null)]      // G9 has no IN-G
    [InlineData("ALL-OF G8", null)]
    [InlineData("G8 OTHER", null)]
    [InlineData("G8 G9", null)]
    public void AReference_ReachesTheOneItsQualifiersName(string qualifiers, int? group)
    {
        var names = Names();
        DataItem[] expected = group is { } g ? [names[g]] : [];
        Assert.Equal(expected, Chains().Qualified(names, qualifiers.Split(' ')));
    }

    [Fact]
    public void AQualifierAboveAll_KeepsEveryDeclaration_AndALaterOneIsFound()
    {
        var (chains, names) = (Chains(), Names());
        Assert.Equal(names, chains.Qualified(names, ["ALL-OF"]));
        names.Add(Item("NM", Item("LATE", null)));
        Assert.Equal([names[^1]], chains.Qualified(names, ["LATE"]));
    }
}
