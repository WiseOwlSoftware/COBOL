// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ A CATALOGUE ENTRY OF A GENERIC TYPE IS IMPORTED OVER EXACTLY ITS ARITY (kb/Work PB6850 R1-3). An entry's text states its
/// declaring type's arity (<c>System.Func`2</c>); <see cref="ReferenceImporter"/> refuses a member, a field or a type imported over
/// any other number of type arguments, so a lowering that forgets them fails when the COBOL program is compiled, never as a
/// reference to the open definition that fails only when the program runs.
/// </summary>
public sealed class ReferenceImporterArityTests
{
    private static ReferenceImporter Importer() => new(IlFixtures.NewModule(nameof(ReferenceImporterArityTests)));

    private static IlType I4 => IlPrimitiveType.Of(IlPrimitive.Int32);

    [Fact]
    public void AMemberOfAGenericType_OverItsArity_IsImported()
    {
        IlMethod made = Importer().Method(RuntimeMembers.Func_2.New, declaringArguments: [I4, I4]);
        Assert.IsType<IlGenericInstanceType>(Assert.IsType<IlMethodRef>(made).DeclaringType);
    }

    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(3)]
    public void AMemberOfAGenericType_OverAnyOtherCount_IsRefused(int count)
    {
        var ex = Assert.Throws<IlModelException>(() => Importer().Method(RuntimeMembers.Func_2.New, declaringArguments: [.. Enumerable.Repeat(I4, count)]));
        Assert.Contains("takes 2 type argument(s)", ex.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void AMemberOfANonGenericType_OverAnyTypeArgument_IsRefused()
    {
        ReferenceImporter imports = Importer();
        Assert.NotNull(imports.Method(RuntimeMembers.Object.New));
        var ex = Assert.Throws<IlModelException>(() => imports.Method(RuntimeMembers.Object.New, declaringArguments: [I4]));
        Assert.Contains("takes 0 type argument(s)", ex.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void AGenericType_IsImportedOverItsArityAlone()
    {
        ReferenceImporter imports = Importer();
        Assert.IsType<IlGenericInstanceType>(imports.Type(RuntimeMembers.Types.Nullable_1, I4));
        Assert.Throws<IlModelException>(() => imports.Type(RuntimeMembers.Types.Nullable_1));
        Assert.Throws<IlModelException>(() => imports.Type(RuntimeMembers.Types.Int128, I4));
        // its definition stays reachable, for an instantiation the lowering builds itself
        Assert.Equal("Nullable`1", imports.Named(RuntimeMembers.Types.Nullable_1).Name);
    }

    [Fact]
    public void ANestedType_TakesItsEnclosersParametersToo()
    {
        IlModule module = IlFixtures.NewModule(nameof(ANestedType_TakesItsEnclosersParametersToo));
        IlAssemblyRef assembly = module.AssemblyRef("Fixture.Generics", new Version(1, 0, 0, 0), []);
        IlTypeRef outer = module.TypeRef(assembly, "Ns", "Outer`2", isValueType: false);
        Assert.Equal(2, ReferenceImporter.GenericArity(outer));
        Assert.Equal(3, ReferenceImporter.GenericArity(module.TypeRef(outer, "Inner`1", isValueType: false)));
        Assert.Equal(2, ReferenceImporter.GenericArity(module.TypeRef(outer, "Plain", isValueType: false)));
    }
}
