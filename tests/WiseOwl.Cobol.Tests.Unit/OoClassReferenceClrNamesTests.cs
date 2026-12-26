// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY TYPE AN OBJECT REFERENCE TO A CLASS MAY BE TYPED BY IS IN THE CLASS'S ONE CENSUS (<see cref="OoClassSymbol.ReferenceClrNames"/>).
/// The emit tree admits a record's object-reference field typed by a class the module does not declare only through that census (the module's
/// <c>EmitModule.OoTypes</c>, which <c>ProgramEmitter.Emit</c> builds from it for the group's classes and the imported ones alike). The allow-list
/// names a carried class's interfaces for the group's own classes and the imported ones alike, so a field typed by an IMPORTED carried
/// class's interface (<c>global::Cobol.P5580LIB.__CLASSIF_P5580A</c>) passes the tree's check (<c>ExternalRepositoryClassImportTests.AClassOfSeveralSuperclasses_IsImportedWithItsWholeLineage</c>).
/// Each case here builds the description the binder builds (<see cref="ObjectRefDescriptor.Class"/>) for every shape a typed reference to a class takes
/// (§2023:13.18.60.4 GR22d and GR22e: FACTORY OF, ONLY, ACTIVE-CLASS) and asks the census for its type, so a shape that types a reference by a name the census
/// omits is red here before any compilation reaches the tree's check.
/// </summary>
public sealed class OoClassReferenceClrNamesTests
{
    public static TheoryData<string?, bool> Classes => new()
    {
        { null, false },             // a class of the group
        { null, true },              // a carried class of the group
        { "P5580LIB", false },       // an imported class (DESIGN-external-repository §10.1)
        { "P5580LIB", true },        // an imported carried class: the case the census once missed
    };

    private static ClrTypeName Imported(string name) => new(name, CsNames.ModuleNamespaceOf("P5580LIB"));

    [Theory]
    [MemberData(nameof(Classes))]
    public void EveryTypedReferenceToTheClass_IsTypedByANameOfItsCensus(string? library, bool carried)
    {
        ClrTypeName clrName = library is null ? new("P5580A") : Imported("P5580A");
        var cls = new OoClassSymbol("P5580A", clrName, library is null ? OoSymbolOrigin.Source : OoSymbolOrigin.Imported)
        {
            IsCarried = carried,
        };
        foreach (var kind in new[] { ObjectRefKind.ObjectClass, ObjectRefKind.ActiveClass })
            foreach (bool factory in new[] { false, true })
                foreach (bool only in new[] { false, true })
                {
                    var reference = new ObjectRefDescriptor(kind, "P5580A", factory, only, ClrName: clrName, Carried: carried);
                    Assert.Contains(reference.Class, cls.ReferenceClrNames);
                }
    }

    [Fact]
    public void AnImportedCarriedClass_NamesItsLibrarysInterfaces()
    {
        var cls = new OoClassSymbol("P5580A", Imported("P5580A"), OoSymbolOrigin.Imported) { IsCarried = true };
        Assert.Equal(
            [Imported("P5580A"), Imported(NamingConvention.FactoryClassPrefix + "P5580A"),
             Imported(NamingConvention.ClassInterfacePrefix + "P5580A"), Imported(NamingConvention.FactoryInterfacePrefix + "P5580A")],
            cls.ReferenceClrNames);
    }

    [Fact]
    public void AClassNotCarried_NamesOnlyItsTwoHalves() =>
        Assert.Equal(new OoClassSymbol("P5580A", new("P5580A"), OoSymbolOrigin.Source).FactoryOrInstanceClrNames,
            new OoClassSymbol("P5580A", new("P5580A"), OoSymbolOrigin.Source).ReferenceClrNames);
}
