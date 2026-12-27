// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Emission;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ A CLASS HIERARCHY THE TREE DECLARES (kb/Work PB7251 wave D; the OO class halves of ISO §2023:9.3, whose methods dispatch on the object's runtime class, §2023:9.3.6): a class
/// derives from a runtime class and runs its constructor (<see cref="ConstructorDecl.Base"/>), declares a new virtual slot (<see cref="MethodSlot.Virtual"/>) a subclass overrides
/// (<see cref="MethodSlot.SealedOverride"/>) and reaches by a base call (<see cref="Call.IsBaseCall"/>), overrides a runtime class's protected property with a protected getter
/// returning a <see cref="TypeOf"/> (its getter named by a Property row), and overrides a runtime factory's <c>__Create</c> with a covariant return. The checker admits it (rules D23, B17, B18), the C# printer prints
/// what Roslyn compiles, and the IL emitter emits the metadata the runtime dispatches through: a call through the base's slot reaches the most derived override.
/// </summary>
public sealed class ClassHierarchyTests
{
    private static ModuleType M(string name) => new(name);

    private static EmitModule Module(Func<EmitBuilder, ImmutableArray<TypeDecl>> build, string name = "T")
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        return new EmitModule([], b.Stamp(new ModuleDecl(name, build(b), [])));
    }

    private static readonly MethodRef Speak = new(new ModuleType("Acct"), "Speak", [], Int, false, 0);

    /// <summary>Acct : BASE, with its constructor's base call, a protected override of <c>__FactoryClassType</c>, the virtual Speak (1) and CallSpeak, which calls Speak through
    /// <c>this</c>; Savings : Acct, whose sealed override of Speak returns the base call's 1 plus 2; FAcct : __FACTORY_BASE, whose protected override of <c>__Create</c> returns
    /// an Acct where the base's returns a BASE.</summary>
    private static EmitModule Hierarchy(string name = "T") => Module(b =>
    [
        TypeOf(b, "Acct", TypeDeclKind.Class,
            constructors: [b.Stamp(new ConstructorDecl([], Visibility.Public, b.Block()) { Base = b.BaseConstructor(RuntimeRefs.BASE.New) })],
            properties:
            [
                b.Stamp(new PropertyDecl("__FactoryClassType", RuntimeRefs.Types.Type, Nullability.Nullable, false, Visibility.Protected, b.Block(b.Return(b.TypeOf(M("FAcct"))))))
                    with { Slot = MethodSlot.Override, Overridden = RuntimeRefs.CobolObject.get___FactoryClassType },
            ],
            methods:
            [
                MethodOf(b, "Speak", Int, body: b.Block(b.Return(K(b, 1)))) with { Slot = MethodSlot.Virtual },
                MethodOf(b, "CallSpeak", Int, body: b.Block(b.Return(b.Call(Speak, b.Load(b.ThisAt(M("Acct"))))))),
            ]) with { BaseType = RuntimeRefs.Types.BASE },
        TypeOf(b, "Savings", TypeDeclKind.SealedClass,
            methods: [MethodOf(b, "Speak", Int, body: b.Block(b.Return(b.Binary(BinaryOp.Add, b.BaseCall(M("Savings"), Speak), K(b, 2))))) with { Slot = MethodSlot.SealedOverride, Overridden = Speak }])
            with { BaseType = M("Acct") },
        TypeOf(b, "FAcct", TypeDeclKind.Class,
            methods:
            [
                MethodOf(b, "__Create", M("Acct"), visibility: Visibility.Protected, body: b.Block(b.Return(b.New(new CtorRef(M("Acct"), []))))) with
                    { Slot = MethodSlot.Override, Overridden = RuntimeRefs.__FACTORY_BASE.__Create },
            ]) with { BaseType = RuntimeRefs.Types.__FACTORY_BASE },
    ], name);

    [Fact]
    public void AHierarchyOfVirtualSlotsOverridesAndBaseCalls_IsSoundForTheChecker() => Assert.Empty(EmitTreeChecker.Check(Hierarchy()));

    [Fact]
    public void TheCSharpPrinter_PrintsTheHierarchyRoslynCompiles()
    {
        string text = PrintDeclared(Hierarchy());
        Assert.Contains("public Acct() : base()", text, StringComparison.Ordinal);
        Assert.Contains("protected override global::System.Type? __FactoryClassType", text, StringComparison.Ordinal);
        Assert.Contains("typeof(FAcct)", text, StringComparison.Ordinal);
        Assert.Contains("public virtual int Speak()", text, StringComparison.Ordinal);
        Assert.Contains("public sealed override int Speak()", text, StringComparison.Ordinal);
        Assert.Contains("base.Speak() + 2", text, StringComparison.Ordinal);
        Assert.Contains("protected override Acct __Create()", text, StringComparison.Ordinal);
        Assert.Empty(CSharpErrors(text));
    }

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void TheIlPrinter_WritesSlotsTheRuntimeDispatchesThrough(string writer)
    {
        var options = new BackendOptions("HierarchyProbe.dll", "HierarchyProbe", EditionInfo.Latest, EmitPdb: false);
        Emitted emitted = Emitted.Write(Writers.Of(writer), IlEmitter.Emit(Hierarchy("HierarchyProbe"), options));
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        emitted.Run(a =>
        {
            Type acct = a.GetTypes().Single(t => t.Name == "Acct"), savings = a.GetTypes().Single(t => t.Name == "Savings"), factory = a.GetTypes().Single(t => t.Name == "FAcct");
            MethodInfo speak = acct.GetMethod("Speak")!;
            Assert.True(speak.IsVirtual && !speak.IsFinal);
            Assert.True(savings.GetMethod("Speak")!.IsFinal);
            // Acct's CallSpeak calls Speak through this by callvirt, so a Savings reaches its override, whose base call runs Acct's Speak non-virtually: 1 + 2
            object saver = Activator.CreateInstance(savings)!;
            Assert.Equal(3, (int)acct.GetMethod("CallSpeak")!.Invoke(saver, null)!);
            Assert.Equal(1, (int)acct.GetMethod("CallSpeak")!.Invoke(Activator.CreateInstance(acct)!, null)!);
            // the protected override of the runtime's protected internal property: a family getter in the runtime's slot, which a call through the runtime's getter reaches
            MethodInfo getter = acct.GetMethod("get___FactoryClassType", BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.DeclaredOnly)!;
            Assert.True(getter.IsFamily && getter.IsVirtual);
            // the getter is a property's, as C# writes it: the Property row names it (ECMA-335 II.22.34, II.22.28), so reflection sees __FactoryClassType of type Type
            PropertyInfo property = acct.GetProperty("__FactoryClassType", BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.DeclaredOnly)!;
            Assert.NotNull(property);
            Assert.Equal(typeof(Type), property.PropertyType);
            Assert.Equal(getter, property.GetMethod);
            Assert.Null(property.SetMethod);
            MethodInfo runtimeGetter = typeof(WiseOwl.Cobol.Runtime.Control.CobolObject).GetMethod("get___FactoryClassType", BindingFlags.Instance | BindingFlags.NonPublic)!;
            Assert.Same(factory, runtimeGetter.Invoke(saver, null));
            // the runtime's New calls __Create through __FACTORY_BASE's slot; the covariant override (newslot, .override, PreserveBaseOverrides) is what it reaches
            object made = factory.GetMethod("__New")!.Invoke(Activator.CreateInstance(factory)!, null)!;
            Assert.Same(acct, made.GetType());
        });
    }
}
