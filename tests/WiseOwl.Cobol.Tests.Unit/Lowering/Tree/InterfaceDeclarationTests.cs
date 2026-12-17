// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Printing;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ AN INTERFACE IS A TYPE THE TREE DECLARES (kb/Work PB7251 wave C1; ISO §2023:11.6, the INTERFACE-ID's contract): a <see cref="TypeDeclKind.Interface"/> holds abstract
/// <see cref="MethodSlot.Abstract"/> methods, the static fields a unit's numeric profiles need, and the interfaces it extends (a module interface by <see cref="ModuleType"/>). The
/// checker admits it (rule D21 holds what it may not hold), the C# printer prints the interface Roslyn compiles, and the IL printer prints the metadata the loader reads: an
/// abstract interface type, an abstract virtual slot per method, an interface list, and its statics initialized by a type initializer.
/// </summary>
public sealed class InterfaceDeclarationTests
{
    private static EmitModule Module(Func<EmitBuilder, ImmutableArray<TypeDecl>> build, string name = "T")
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        return new EmitModule([], b.Stamp(new ModuleDecl(name, build(b), [])));
    }

    private static ModuleType M(string name) => new(name);

    private static EmitModule Contract(string name = "T") => Module(b =>
    [
        TypeOf(b, "IBase", TypeDeclKind.Interface, methods: [MethodOf(b, "Area", Int, parameters: [ParamOf(b, "width", Int)], body: b.Block()) with { Slot = MethodSlot.Abstract }],
            fields: [FieldOf(b, "Scale", Int, isStatic: true, isReadOnly: true) with { Initializer = K(b, 3) }]),
        TypeOf(b, "IDerived", TypeDeclKind.Interface, interfaces: [M("IBase")],
            methods:
            [
                MethodOf(b, "Perimeter", Int, body: b.Block()) with { Slot = MethodSlot.Abstract },
                MethodOf(b, "Area", Int, parameters: [ParamOf(b, "width", Int)], body: b.Block()) with { Slot = MethodSlot.Abstract, HidesInherited = true },
            ]),
    ], name);

    /// <summary>An open class a class derives from and implements a module interface with (ECMA-335 II.10.1.1, II.12.2): the checker admits it (D22), the C# printer states the
    /// base first, and Roslyn compiles it.</summary>
    private static EmitModule Hierarchy() => Module(b =>
    [
        TypeOf(b, "IShape", TypeDeclKind.Interface, methods: [MethodOf(b, "Area", Int, parameters: [ParamOf(b, "width", Int)], body: b.Block()) with { Slot = MethodSlot.Abstract }]),
        TypeOf(b, "Root", TypeDeclKind.Class),
        TypeOf(b, "Square", TypeDeclKind.SealedClass, interfaces: [M("IShape")], methods: [MethodOf(b, "Area", Int, parameters: [ParamOf(b, "width", Int)])]) with { BaseType = M("Root") },
    ]);

    [Fact]
    public void ADerivedClassThatImplementsAModuleInterface_IsSoundAndCompiles()
    {
        Assert.Empty(EmitTreeChecker.Check(Hierarchy()));
        string text = PrintDeclared(Hierarchy());
        Assert.Contains("public sealed class Square : Root, IShape", text, StringComparison.Ordinal);
        Assert.Empty(CSharpErrors(text));
    }

    [Fact]
    public void AnInterfaceOfAbstractMethodsAndStatics_IsSoundForTheChecker() => Assert.Empty(EmitTreeChecker.Check(Contract()));

    [Fact]
    public void TheCSharpPrinter_PrintsTheInterfaceRoslynCompiles()
    {
        string text = PrintDeclared(Contract());
        Assert.Contains("public interface IBase", text, StringComparison.Ordinal);
        Assert.Contains("public interface IDerived : IBase", text, StringComparison.Ordinal);
        Assert.Contains("new int Area(int width);", text, StringComparison.Ordinal);   // the hiding slot states new, which only the C# text spells
        Assert.Empty(CSharpErrors(text));
    }

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void TheIlPrinter_WritesAnAbstractInterfaceTheLoaderReads(string writer)
    {
        var options = new BackendOptions("InterfaceProbe.dll", "InterfaceProbe", EditionInfo.Latest, EmitPdb: false);
        Emitted emitted = Emitted.Write(Writers.Of(writer), IlPrinter.Print(Contract("InterfaceProbe"), options));
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        emitted.Run(a =>
        {
            Type baseType = a.GetTypes().Single(t => t.Name == "IBase"), derived = a.GetTypes().Single(t => t.Name == "IDerived");
            Assert.True(baseType.IsInterface && derived.IsInterface);
            Assert.Contains(baseType, derived.GetInterfaces());
            MethodInfo area = baseType.GetMethod("Area")!;
            Assert.True(area.IsAbstract && area.IsVirtual);
            Assert.Equal(typeof(int), area.ReturnType);
            Assert.Equal(3, (int)baseType.GetField("Scale")!.GetValue(null)!);   // the type initializer ran the static's initializer
            Assert.True(derived.GetMethod("Perimeter")!.IsAbstract);
        });
    }
}
