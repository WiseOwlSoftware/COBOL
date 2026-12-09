// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY TYPE AN OBJECT REFERENCE TO A CLASS MAY BE TYPED BY IS IN THE CLASS'S ONE CENSUS (<see cref="OoClassSymbol.ReferenceClrNames"/>; kb/Work PB6939,
/// PB6947). The emit tree admits a record's object-reference field typed by a class the module does not declare only through that census (the module's
/// <c>EmitModule.OoTypes</c>, which <c>ProgramEmitter.Emit</c> builds from it for the group's classes and the imported ones alike). Before it, the allow-list
/// named a carried class's interfaces for the group's own classes only, so a field typed by an IMPORTED carried class's interface
/// (<c>global::Cobol.P5580LIB.__CLASSIF_P5580A</c>) failed the tree's check (<c>ExternalRepositoryClassImportTests.AClassOfSeveralSuperclasses_IsImportedWithItsWholeLineage</c>).
/// Each case here builds the description the binder builds (<see cref="ObjectRefDescriptor.ClrTypeName"/>) for every shape a typed reference to a class takes
/// (§2023:13.18.60.4 GR22d and GR22e: FACTORY OF, ONLY, ACTIVE-CLASS) and asks the census for its type, so a shape that types a reference by a name the census
/// omits is red here before any compilation reaches the tree's check.
/// </summary>
public sealed class OoClassReferenceClrNamesTests
{
    public static TheoryData<string, bool> Classes => new()
    {
        { "P5580A", false },                              // a class of the group
        { "P5580A", true },                               // a carried class of the group
        { "global::Cobol.P5580LIB.P5580A", false },       // an imported class (DESIGN-external-repository §10.1: its full name under global::)
        { "global::Cobol.P5580LIB.P5580A", true },        // an imported carried class: the case the census once missed
    };

    [Theory]
    [MemberData(nameof(Classes))]
    public void EveryTypedReferenceToTheClass_IsTypedByANameOfItsCensus(string clrName, bool carried)
    {
        var cls = new OoClassSymbol("P5580A", clrName, clrName.StartsWith("global::", StringComparison.Ordinal) ? OoSymbolOrigin.Imported : OoSymbolOrigin.Source)
        {
            IsCarried = carried,
        };
        foreach (var kind in new[] { ObjectRefKind.ObjectClass, ObjectRefKind.ActiveClass })
            foreach (bool factory in new[] { false, true })
                foreach (bool only in new[] { false, true })
                {
                    var reference = new ObjectRefDescriptor(kind, "P5580A", factory, only, ClrName: clrName, Carried: carried);
                    Assert.Contains(reference.ClrTypeName, cls.ReferenceClrNames);
                }
    }

    [Fact]
    public void AnImportedCarriedClass_NamesItsLibrarysInterfaces()
    {
        var cls = new OoClassSymbol("P5580A", "global::Cobol.P5580LIB.P5580A", OoSymbolOrigin.Imported) { IsCarried = true };
        Assert.Equal(
            ["global::Cobol.P5580LIB.P5580A", NamingConvention.FactoryClassName("global::Cobol.P5580LIB.P5580A"),
             "global::Cobol.P5580LIB." + NamingConvention.ClassInterfacePrefix + "P5580A", "global::Cobol.P5580LIB." + NamingConvention.FactoryInterfacePrefix + "P5580A"],
            cls.ReferenceClrNames);
    }

    [Fact]
    public void AClassNotCarried_NamesOnlyItsTwoHalves() =>
        Assert.Equal(new OoClassSymbol("P5580A", "P5580A", OoSymbolOrigin.Source).FactoryOrInstanceClrNames,
            new OoClassSymbol("P5580A", "P5580A", OoSymbolOrigin.Source).ReferenceClrNames);
}
