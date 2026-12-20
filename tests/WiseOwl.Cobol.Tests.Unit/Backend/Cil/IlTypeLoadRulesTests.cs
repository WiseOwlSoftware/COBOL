// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Emission;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Backend.Cil.IlFixtures;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ A TYPE THE RUNTIME WOULD NOT LOAD FAILS THE COMPILE ON THE IL PATH (kb/Work PB7483; <see cref="IlTypeLoadRules"/>). Before the rules, a lowering defect that
/// left an interface member without an implementation passed both CIL writers and the program died at its first use of the type with a <c>TypeLoadException</c>
/// and no output, where Roslyn refuses the same tree (CS0738). Each refusal below is a type the CLR refuses to load, for the reason ECMA-335 states; each
/// acceptance is a type both writers write and the CLR loads and runs, so the rules refuse nothing the loader accepts.
/// </summary>
public sealed class IlTypeLoadRulesTests
{
    private const TypeAttributes Class = TypeAttributes.Public | TypeAttributes.BeforeFieldInit;
    private const TypeAttributes Interface = TypeAttributes.Public | TypeAttributes.Interface | TypeAttributes.Abstract;
    private const MethodAttributes Ctor = MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName;
    private const MethodAttributes NewSlot = MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.NewSlot | MethodAttributes.Virtual;
    private const MethodAttributes AbstractSlot = NewSlot | MethodAttributes.Abstract;
    private const MethodAttributes Override = MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.Virtual;
    private const MethodAttributes Explicit = MethodAttributes.Private | MethodAttributes.HideBySig | MethodAttributes.NewSlot | MethodAttributes.Virtual | MethodAttributes.Final;

    // ── the IL path: the emit tree, printed by the IL emitter ────────────────────────────────────────────────────────

    /// <summary><c>interface IShape { int Area(); }</c> and <c>sealed class Square : IShape { public R Area() => 4; }</c>.</summary>
    private static EmitModule Squares(Primitive area)
    {
        var returns = new PrimitiveType(area);
        var slot = new MethodDecl("Area", [], new PrimitiveType(Primitive.Int32), Nullability.Oblivious, false, Visibility.Public, new Block([]), [])
            { Slot = MethodSlot.Abstract };
        var shape = new TypeDecl("IShape", TypeDeclKind.Interface, Visibility.Public, [], [slot], []);
        var method = new MethodDecl("Area", [], returns, Nullability.Oblivious, false, Visibility.Public,
            new Block([new Return(new Constant(returns, area == Primitive.Int64 ? (object)4L : 4))]), []);
        var square = new TypeDecl("Square", TypeDeclKind.SealedClass, Visibility.Public, [new ModuleType("IShape")], [method], []);
        return new EmitModule([], new ModuleDecl("TypeLoadProbe", [shape, square], []));
    }

    private static IlModule PrintSquares(Primitive area) =>
        IlEmitter.Emit(Squares(area), new BackendOptions("TypeLoadProbe.dll", "TypeLoadProbe", EditionInfo.Latest, EmitPdb: false));

    /// <summary>Square's Area returns a <c>long</c>, so no method implements <c>IShape.Area()</c>, which returns an <c>int</c> (the shape of kb/Work PB7266: C# refuses
    /// it with CS0738). The module does not finish, so neither writer is handed a type the runtime would not load; the CIL back end reports the refusal as its
    /// compiler-defect diagnostic (<c>CilBackend.DefectCode</c>, CIL0003).</summary>
    [Fact]
    public void TheIlPath_RefusesAClassThatLeavesAnInterfaceMemberWithoutAnImplementation()
    {
        IlModule module = PrintSquares(Primitive.Int64);
        var refused = Assert.Throws<IlModelException>(() => module.Finish());
        Assert.Contains("Square implements", refused.Message, StringComparison.Ordinal);
        Assert.Contains("IShape and no method implements its member Area()i4", refused.Message, StringComparison.Ordinal);
        Assert.Contains("ECMA-335 II.12.2", refused.Message, StringComparison.Ordinal);
    }

    /// <summary>The same class whose Area returns an <c>int</c> implements the member, and each writer's assembly loads and dispatches through the interface.</summary>
    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void TheIlPath_LoadsTheClassWhoseMethodImplementsTheMember(string writer) =>
        Emitted.Write(Writers.Of(writer), PrintSquares(Primitive.Int32)).Run(a =>
        {
            object square = Activator.CreateInstance(a.GetTypes().Single(t => t.Name == "Square"))!;
            Assert.Equal(4, a.GetTypes().Single(t => t.Name == "IShape").GetMethod("Area")!.Invoke(square, []));
        });

    // ── the rules, each on a module built by hand ────────────────────────────────────────────────────────────────────

    private static readonly ReferencedTypeShapes s_references = new(ReferencePaths());

    private static Dictionary<string, string> ReferencePaths()
    {
        var paths = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: an assembly's simple name
        foreach (string path in AssemblyPackager.ReferenceAssemblyPaths.Append(AssemblyPackager.RuntimePath))
            paths[Path.GetFileNameWithoutExtension(path)] = path;
        return paths;
    }

    /// <summary>A module that states the compilation's references (as the IL emitter's does), and the framework it names.</summary>
    private static (IlModule Module, Bcl Bcl, IlMethodRef ObjectCtor) Module(string name)
    {
        IlModule m = NewModule(name);
        var bcl = new Bcl(m);
        m.ReferencedTypes = s_references;
        return (m, bcl, m.MethodRef(bcl.Object, ".ctor", Instance(IlFixtures.Void)));
    }

    private static IlMethodDef Constructor(IlTypeDef type, IlMethod baseCtor) =>
        Method(type, ".ctor", Instance(IlFixtures.Void), [], b => { b.EmitArgument(IlOp.Ldarg, 0); b.Emit(IlOp.Call, baseCtor); b.Emit(IlOp.Ret); }, Ctor);

    private static IlMethodDef Returns(IlTypeDef type, string name, int value, MethodAttributes flags, params IlType[] parameters) =>
        Method(type, name, Instance(I4, parameters), [.. parameters.Select((_, i) => "p" + i)], b => { b.Emit(IlOp.Ldc_I4, value); b.Emit(IlOp.Ret); }, flags);

    private static void Refused(IlModule module, params string[] fragments)
    {
        var refused = Assert.Throws<IlModelException>(() => module.Finish());
        foreach (string fragment in fragments) Assert.Contains(fragment, refused.Message, StringComparison.Ordinal);
    }

    /// <summary>ECMA-335 II.10.1.4: a type with an abstract method is abstract.</summary>
    [Fact]
    public void AClassThatIsNotAbstract_DeclaresNoAbstractMethod()
    {
        var (m, bcl, objectCtor) = Module(nameof(AClassThatIsNotAbstract_DeclaresNoAbstractMethod));
        IlTypeDef concrete = m.DefineType("Fixtures", "Concrete", Class, bcl.Object);
        Constructor(concrete, objectCtor);
        concrete.DefineMethod("Area", AbstractSlot, Instance(I4), []);
        Refused(m, "Fixtures.Concrete is a class that is not abstract and declares the abstract method Area", "ECMA-335 II.10.1.4");
    }

    /// <summary><c>abstract class Shape { abstract int Area(); }</c> and <c>class Square : Shape</c>, whose Area is <paramref name="area"/>.</summary>
    private static IlModule Shapes(string name, MethodAttributes? area)
    {
        var (m, bcl, objectCtor) = Module(name);
        IlTypeDef shape = m.DefineType("Fixtures", "Shape", Class | TypeAttributes.Abstract, bcl.Object);
        IlMethodDef shapeCtor = Constructor(shape, objectCtor);
        shape.DefineMethod("Area", AbstractSlot, Instance(I4), []);
        IlTypeDef square = m.DefineType("Fixtures", "Square", Class, shape);
        Constructor(square, shapeCtor);
        if (area is { } flags) Returns(square, "Area", 4, flags);
        return m;
    }

    /// <summary>ECMA-335 II.10.3: an abstract method a class inherits is overridden, or the class is abstract. A method of the name and signature that takes a new slot
    /// hides the abstract one instead of overriding it.</summary>
    [Fact]
    public void AnInheritedAbstractMethod_IsOverridden()
    {
        const string Leaves = "Fixtures.Square is a class that is not abstract and leaves the abstract method [Fixture.";
        Refused(Shapes("NoOverride", null), Leaves, "Fixtures.Shape::Area()i4 without an override", "ECMA-335 II.10.3");
        Refused(Shapes("NewSlotHides", NewSlot), Leaves, "ECMA-335 II.10.3");
    }

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void AnOverride_ImplementsTheInheritedAbstractMethod(string writer) =>
        Emitted.Write(Writers.Of(writer), Shapes("Overrides", Override)).Run(a =>
            Assert.Equal(4, a.GetType("Fixtures.Shape")!.GetMethod("Area")!.Invoke(Activator.CreateInstance(a.GetType("Fixtures.Square")!), [])));

    /// <summary><c>sealed class Point : IComparable&lt;Point&gt;</c>, whose CompareTo(Point) has <paramref name="compareTo"/>: a member of a generic interface of the
    /// framework, read from the reference assembly with the instance's argument put for its parameter.</summary>
    private static IlModule Points(string name, MethodAttributes compareTo)
    {
        var (m, bcl, objectCtor) = Module(name);
        IlTypeDef point = m.DefineType("Fixtures", "Point", Class | TypeAttributes.Sealed, bcl.Object);
        point.AddInterface(m.Generic(bcl.Type("System", "IComparable`1"), point));
        Constructor(point, objectCtor);
        Returns(point, "CompareTo", 7, compareTo, point);
        return m;
    }

    /// <summary>ECMA-335 II.12.2: a public method of the name and signature implements an interface's member only when it is virtual.</summary>
    [Fact]
    public void AGenericFrameworkInterfaceMember_NeedsAVirtualMethod() =>
        Refused(Points("NotVirtual", MethodAttributes.Public | MethodAttributes.HideBySig),
            "implements [System.Runtime]System.IComparable`1<[Fixture.NotVirtual]Fixtures.Point> and no method implements its member CompareTo([Fixture.NotVirtual]Fixtures.Point)i4");

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void AVirtualMethod_ImplementsTheGenericFrameworkInterfaceMember(string writer) =>
        Emitted.Write(Writers.Of(writer), Points("Virtual", NewSlot | MethodAttributes.Final)).Run(a =>
        {
            Type point = a.GetType("Fixtures.Point")!;
            object p = Activator.CreateInstance(point)!;
            Assert.Equal(7, typeof(IComparable<>).MakeGenericType(point).GetMethod("CompareTo")!.Invoke(p, [p]));
        });

    /// <summary>ECMA-335 II.12.2: the search for an interface member's implementation goes through the base classes, so <c>object.ToString</c> implements a module
    /// interface's <c>string ToString()</c>; a member no class of the chain has is refused.</summary>
    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void ABaseClassOfAnotherAssembly_ImplementsAnInterfaceMember(string writer) =>
        Emitted.Write(Writers.Of(writer), Texts("ToString", "Text")).Run(a =>
            Assert.Equal("Fixtures.Plain", a.GetType("Fixtures.IText")!.GetMethod("ToString")!.Invoke(Activator.CreateInstance(a.GetType("Fixtures.Plain")!), [])));

    [Fact]
    public void AMemberNoClassOfTheChainHas_IsRefused() =>
        Refused(Texts("Describe", "Describe"), "Fixtures.Plain implements [Fixture.Describe]Fixtures.IText and no method implements its member Describe()string");

    private static IlModule Texts(string member, string name)
    {
        var (m, bcl, objectCtor) = Module(name);
        IlTypeDef text = m.DefineType("Fixtures", "IText", Interface, null);
        text.DefineMethod(member, AbstractSlot, Instance(Str), []);
        IlTypeDef plain = m.DefineType("Fixtures", "Plain", Class | TypeAttributes.Sealed, bcl.Object);
        plain.AddInterface(text);
        Constructor(plain, objectCtor);
        return m;
    }

    /// <summary>ECMA-335 II.22.27: each MethodImpl row's body is virtual, its declaration is a virtual method that is not final of a base class or an implemented
    /// interface, and the two signatures agree.</summary>
    [Fact]
    public void AMethodImplRow_IsOneTheLoaderAccepts()
    {
        Refused(Explicitly("BodyNotVirtual", MethodAttributes.Private | MethodAttributes.HideBySig, I4, implements: true), "which is not virtual", "ECMA-335 II.22.27");
        Refused(Explicitly("NotImplemented", Explicit, I4, implements: false), "is neither a base class of Fixtures.Point nor an interface it implements");
        Refused(Explicitly("OtherReturn", Explicit, Bool, implements: true), "whose signature ([Fixture.OtherReturn]Fixtures.Point)bool is not the declaration's ([Fixture.OtherReturn]Fixtures.Point)i4");

        var (m, bcl, objectCtor) = Module("FinalDeclaration");
        IlTypeDef sealedSlot = m.DefineType("Fixtures", "Base", Class, bcl.Object);
        IlMethodDef baseCtor = Constructor(sealedSlot, objectCtor);
        IlMethodDef seal = Returns(sealedSlot, "Seal", 1, NewSlot | MethodAttributes.Final);
        IlTypeDef derived = m.DefineType("Fixtures", "Derived", Class, sealedSlot);
        Constructor(derived, baseCtor);
        derived.AddOverride(Returns(derived, "Fixtures.Base.Seal", 2, Explicit), seal);
        Refused(m, "which is final", "ECMA-335 II.22.27");
    }

    /// <summary><c>sealed class Point</c> whose explicit <c>IComparable&lt;Point&gt;.CompareTo</c> has <paramref name="flags"/> and returns <paramref name="returns"/>,
    /// listing the interface when <paramref name="implements"/>.</summary>
    private static IlModule Explicitly(string name, MethodAttributes flags, IlType returns, bool implements)
    {
        var (m, bcl, objectCtor) = Module(name);
        IlTypeDef point = m.DefineType("Fixtures", "Point", Class | TypeAttributes.Sealed, bcl.Object);
        IlGenericInstanceType comparable = m.Generic(bcl.Type("System", "IComparable`1"), point);
        if (implements) point.AddInterface(comparable);
        Constructor(point, objectCtor);
        IlMethodDef body = Method(point, "System.IComparable<Fixtures.Point>.CompareTo", Instance(returns, point), ["other"],
            b => { b.Emit(IlOp.Ldc_I4, 0); b.Emit(IlOp.Ret); }, flags);
        point.AddOverride(body, m.MethodRef(comparable, "CompareTo", Instance(I4, IlGenericParameterType.OfType(0))));
        return m;
    }

    /// <summary>ECMA-335 II.10.3.3: an override does not narrow the access of the method it overrides.</summary>
    [Fact]
    public void AnOverride_DoesNotNarrowAccess()
    {
        var (m, bcl, objectCtor) = Module("Narrows");
        IlTypeDef open = m.DefineType("Fixtures", "Base", Class, bcl.Object);
        IlMethodDef baseCtor = Constructor(open, objectCtor);
        Returns(open, "Area", 1, NewSlot);
        IlTypeDef derived = m.DefineType("Fixtures", "Derived", Class, open);
        Constructor(derived, baseCtor);
        Returns(derived, "Area", 2, (Override & ~MethodAttributes.Public) | MethodAttributes.Family);
        Refused(m, "Fixtures.Derived's method Area()i4 overrides an inherited Public method as Family", "ECMA-335 II.10.3.3");
    }

    /// <summary>A class or interface no reference of the compilation defines cannot be loaded, so a type that implements one is refused, as Roslyn refuses a base or
    /// interface it cannot resolve.</summary>
    [Fact]
    public void AnInterfaceNoReferenceDefines_IsRefused()
    {
        var (m, bcl, objectCtor) = Module("Unresolved");
        IlTypeDef t = m.DefineType("Fixtures", "T", Class | TypeAttributes.Sealed, bcl.Object);
        t.AddInterface(bcl.Type("System", "INoSuchInterface"));
        Constructor(t, objectCtor);
        Refused(m, "[System.Runtime]System.INoSuchInterface is a class or interface the module's types extend or implement, and no reference of the compilation defines it");
    }
}
