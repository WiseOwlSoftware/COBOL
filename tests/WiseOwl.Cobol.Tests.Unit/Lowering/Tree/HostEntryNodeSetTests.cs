// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The node-set additions the host entry class needs (kb/Work PB6912 step 1; DESIGN-emit-tree.md sections 2 and 6): a <c>ref</c> parameter and the address of one passed on, an
/// attribute on a parameter and on a return value, an attribute's array argument, and a closure environment whose lambdas read and write a captured variable, one of them
/// block-bodied. Each shape the checker passes is C# Roslyn compiles, printed as the emitters wrote it; the defects are the planted ones of
/// <see cref="EmitDeclarationRulesTests"/> (D12i to D12l, D15d to D15k, B1k) and the captured-variable flow below.
/// </summary>
public sealed class HostEntryNodeSetTests
{
    private static readonly EmitType NotNull = new RuntimeType(new TypeRef("System.Runtime", "System.Diagnostics.CodeAnalysis", "NotNullAttribute", 0));
    private static readonly EmitType MemberNotNull = new RuntimeType(new TypeRef("System.Runtime", "System.Diagnostics.CodeAnalysis", "MemberNotNullAttribute", 0));
    private static readonly EmitType ActionOfInt = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Action`1", 1)), [Int]);
    private static readonly ModuleType C = new("C");

    private static AttributeUse Attribute(EmitBuilder b, EmitType type, ImmutableArray<EmitType> parameters, params EmitExpr[] args) =>
        b.Stamp(new AttributeUse(new CtorRef(type, parameters), [.. args], []));

    /// <summary>A module of one class <c>C</c>: <c>Bump(ref int r)</c> stores through its <c>ref</c> parameter, which carries an attribute; <c>Twice(ref int a)</c> passes its own
    /// <c>ref</c> parameter on by address and returns a value whose return carries an attribute, under an attribute of an array argument; <c>Closure(int seed)</c> declares a
    /// captured variable, stores it, makes an expression-bodied reader and a block-bodied writer of it, and returns it.</summary>
    private static EmitModule Shapes()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var r = b.Stamp(new ParameterDecl("r", Int, Nullability.Oblivious, null, RefKind: EmitRefKind.Ref)) with { Attributes = [Attribute(b, NotNull, [])] };
        var bump = MethodOf(b, "Bump", isStatic: true, parameters: [r], body: b.Block(
            b.Do(b.Store(b.ParamAt(0, "r", Int), b.Binary(BinaryOp.Add, b.Load(b.ParamAt(0, "r", Int)), b.Constant(Int, 1))))));
        var a = b.Stamp(new ParameterDecl("a", Int, Nullability.Oblivious, null, RefKind: EmitRefKind.Ref));
        var bumpRef = new MethodRef(C, "Bump", [new ByRefType(Int, EmitRefKind.Ref)], VoidT, true, 0);
        var twice = MethodOf(b, "Twice", Int, isStatic: true, parameters: [a], body: b.Block(
            b.Do(b.Call(bumpRef, null, b.AddressOf(b.ParamAt(0, "a", Int)))),
            b.Do(b.Call(bumpRef, null, b.AddressOf(b.ParamAt(0, "a", Int)))),
            b.Return(b.Load(b.ParamAt(0, "a", Int))))) with
        {
            Attributes = [Attribute(b, MemberNotNull, [new ArrayType(Str)], b.ArrayInit(Str, b.Constant(Str, "x"), b.Constant(Str, "y")))],
            ReturnAttributes = [Attribute(b, NotNull, [])],
        };
        var cell = b.NewLocal("cell", Int);
        var get = b.NewLocal("get", FuncOfInt);
        var set = b.NewLocal("set", ActionOfInt);
        int env = b.NewEnvironment();
        var closure = MethodOf(b, "Closure", Int, isStatic: true, parameters: [ParamOf(b, "seed", Int)], body: b.Block(
            b.DisplayClass(env, [cell], false, b.Block(
                b.Do(b.Store(b.Captured(env, cell), b.Load(b.ParamAt(0, "seed", Int)))),
                b.LocalDecl(get, b.Lambda(env, [], b.Block(b.Return(b.Load(b.Captured(env, cell)))), FuncOfInt, isStatic: false)),
                b.LocalDecl(set, b.Lambda(env, [ParamOf(b, "v", Int)], b.Block(b.Do(b.Store(b.Captured(env, cell), b.Load(b.ParamAt(0, "v", Int))))), ActionOfInt, isStatic: false)),
                b.Return(b.Load(b.Captured(env, cell)))))));
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [bump, twice, closure])], [])));
    }

    [Fact]
    public void TheHostEntryShapes_AreClean_AndCompile()
    {
        var module = Shapes();
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains("public static void Bump([global::System.Diagnostics.CodeAnalysis.NotNullAttribute] ref int r)", text, StringComparison.Ordinal);
        Assert.Contains("[global::System.Diagnostics.CodeAnalysis.MemberNotNullAttribute(new string[] { \"x\", \"y\" })]", text, StringComparison.Ordinal);
        Assert.Contains("[return: global::System.Diagnostics.CodeAnalysis.NotNullAttribute]", text, StringComparison.Ordinal);
        Assert.Contains("C.Bump(ref a);", text, StringComparison.Ordinal);
        // the environment prints as its local, declared with no initializer (no IL), then its scope's statements; the writer is block-bodied
        Assert.Contains("int cell;", text, StringComparison.Ordinal);
        Assert.Contains("global::System.Func<int> get = () => cell;", text, StringComparison.Ordinal);
        Assert.Contains("global::System.Action<int> set = (int v) => { cell = v; };", text, StringComparison.Ordinal);
    }

    /// <summary>A captured variable is a variable (kb/Work PB6912): C# holds it to definite assignment where it is read and where a lambda that reads it is made (CS0165), and the
    /// C# printer declares it with no initializer, so the checker holds the same.</summary>
    [Fact]
    public void ACapturedVariable_ReadBeforeItIsStored_IsRefused_AndSoIsCSharp()
    {
        var module = Closure(storeFirst: false, lambdaFirst: false);
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains("captured variable 'cell' is read before it is definitely assigned", StringComparison.Ordinal));
        Assert.Contains("CS0165", CSharpErrors(PrintDeclared(module)));
    }

    [Fact]
    public void ALambdaMadeBeforeItsCapturedVariableIsStored_IsRefused_AndSoIsCSharp()
    {
        var module = Closure(storeFirst: true, lambdaFirst: true);
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains("captured variable 'cell' is read by a lambda made before it is definitely assigned", StringComparison.Ordinal));
        Assert.Contains("CS0165", CSharpErrors(PrintDeclared(module)));
    }

    [Fact]
    public void ALambdaMadeAfterItsCapturedVariableIsStored_IsClean() => Assert.Empty(EmitTreeChecker.Check(Closure(storeFirst: true, lambdaFirst: false)));

    /// <summary>Review R1-1 (kb/Work PB6912): a lambda of an inner environment that reads a variable of the enclosing one, stored before the lambda is made, is clean, as Roslyn
    /// compiles it (<c>int a; a = 1; int b; b = 2; Func&lt;int&gt; f = () =&gt; a + b;</c> across two environments); made before the outer store it is refused, as is the C#.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ALambdaReadingAnEnclosingEnvironment_IsHeldToThatEnvironmentsStores(bool outerStoredFirst)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var a = b.NewLocal("a", Int);
        var c = b.NewLocal("c", Int);
        var f = b.NewLocal("f", FuncOfInt);
        int outer = b.NewEnvironment(), inner = b.NewEnvironment();
        var storeA = b.Do(b.Store(b.Captured(outer, a), b.Constant(Int, 1)));
        var reader = b.LocalDecl(f, b.Lambda(inner, [], b.Block(b.Return(b.Binary(BinaryOp.Add, b.Load(b.Captured(outer, a)), b.Load(b.Captured(inner, c))))), FuncOfInt, isStatic: false));
        ImmutableArray<EmitStmt> innerScope = outerStoredFirst
            ? [b.Do(b.Store(b.Captured(inner, c), b.Constant(Int, 2))), reader, b.Return(b.Load(b.Captured(inner, c)))]
            : [b.Do(b.Store(b.Captured(inner, c), b.Constant(Int, 2))), reader, storeA, b.Return(b.Load(b.Captured(inner, c)))];
        ImmutableArray<EmitStmt> outerScope = outerStoredFirst ? [storeA, b.DisplayClass(inner, [c], false, b.Block(innerScope))] : [b.DisplayClass(inner, [c], false, b.Block(innerScope))];
        var method = MethodOf(b, "Nested", Int, isStatic: true, body: b.Block(b.DisplayClass(outer, [a], false, b.Block(outerScope))));
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [method])], [])));
        var findings = EmitTreeChecker.Check(module);
        var errors = CSharpErrors(PrintDeclared(module));
        if (outerStoredFirst)
        {
            Assert.Empty(findings);
            Assert.Empty(errors);
        }
        else
        {
            Assert.Contains(findings, x => x.Message.Contains("captured variable 'a' is read by a lambda made before it is definitely assigned", StringComparison.Ordinal));
            Assert.Contains("CS0165", errors);
        }
    }

    /// <summary>A method of one environment holding <c>cell</c>: a reader lambda made before or after the store of <c>cell</c>, or no store at all before the return reads it.</summary>
    private static EmitModule Closure(bool storeFirst, bool lambdaFirst)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var cell = b.NewLocal("cell", Int);
        var get = b.NewLocal("get", FuncOfInt);
        int env = b.NewEnvironment();
        var store = b.Do(b.Store(b.Captured(env, cell), b.Constant(Int, 1)));
        var reader = b.LocalDecl(get, b.Lambda(env, [], b.Block(b.Return(b.Load(b.Captured(env, cell)))), FuncOfInt, isStatic: false));
        ImmutableArray<EmitStmt> statements = !storeFirst ? [reader, b.Return(b.Load(b.Captured(env, cell)))]
            : lambdaFirst ? [reader, store, b.Return(b.Load(b.Captured(env, cell)))]
            : [store, reader, b.Return(b.Load(b.Captured(env, cell)))];
        var method = MethodOf(b, "Closure", Int, isStatic: true, body: b.Block(b.DisplayClass(env, [cell], false, b.Block(statements))));
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [method])], [])));
    }
}
