// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Emission;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ A LAMBDA READS THE VARIABLE IT NAMES, WHEREVER THE VARIABLE IS DECLARED (<see cref="Closures"/>; ECMA-334 §12.21.6.2). Each program here is built as an emitter builds it, of
/// ordinary locals and parameters, converted as <see cref="Lowerer"/> converts a module, checked, compiled as C# and run as each IL writer's image. The value is computed by hand from the program its
/// summary states. A tree that skipped the conversion is refused by the IL printer.
/// </summary>
public sealed class ClosuresTests
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly GenericInstance FuncOfInt = new(RuntimeRefs.Types.Func_1, [Int]);
    private static readonly GenericInstance FuncOfIntInt = new(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, Int]);

    private static Constant K(EmitBuilder b, int value) => b.Constant(Int, value);
    private static EmitExpr Read(EmitBuilder b, Local local) => b.Load(b.LocalAt(local));
    private static EmitExpr Add(EmitBuilder b, EmitExpr left, EmitExpr right) => b.Binary(BinaryOp.Add, left, right);
    private static EmitStmt Set(EmitBuilder b, Local local, EmitExpr value) => b.Do(b.Store(b.LocalAt(local), value));
    private static EmitExpr N(EmitBuilder b) => b.Load(b.ParamAt(0, "n", Int));
    private static EmitExpr Invoke(EmitBuilder b, EmitExpr function) => b.Call(RuntimeRefs.Func_1.Invoke.On(Int), function);
    private static Lambda Returning(EmitBuilder b, EmitExpr value) => b.Lambda(null, [], b.Block(b.Return(value)), FuncOfInt, isStatic: false);
    private static ParameterDecl Parameter(EmitBuilder b, string name, EmitType type, EmitRefKind kind = EmitRefKind.None) =>
        b.Stamp(new ParameterDecl(name, type, Nullability.Oblivious, null, RefKind: kind));

    /// <summary>The bodies of <c>int Run(int n)</c>, by name, each with what it returns for 4.</summary>
    private static readonly Dictionary<string, (Func<EmitBuilder, Block> Body, int Expected)> s_programs = new()
    {
        // { int r = 0; { int x = n + 1; { r = (() => x + 10)(); } } return r; }: the local is declared in a block inside the body, and the lambda made in one inside that
        ["a local of a nested block"] = (b =>
        {
            Local r = b.NewLocal("r", Int), x = b.NewLocal("x", Int);
            return b.Block(b.LocalDecl(r, K(b, 0)),
                b.Block(b.LocalDecl(x, Add(b, N(b), K(b, 1))), b.Block(Set(b, r, Invoke(b, Returning(b, Add(b, Read(b, x), K(b, 10))))))),
                b.Return(Read(b, r)));
        }, 15),
        // { int x = 1; Func<int> f = () => { x = x + n; return x; }; f(); x = x + 100; return f(); }: one variable, stored by both
        ["a local both store"] = (b =>
        {
            Local x = b.NewLocal("x", Int), f = b.NewLocal("f", FuncOfInt);
            return b.Block(b.LocalDecl(x, K(b, 1)),
                b.LocalDecl(f, b.Lambda(null, [], b.Block(Set(b, x, Add(b, Read(b, x), N(b))), b.Return(Read(b, x))), FuncOfInt, isStatic: false)),
                b.Do(Invoke(b, Read(b, f))),
                Set(b, x, Add(b, Read(b, x), K(b, 100))),
                b.Return(Invoke(b, Read(b, f))));
        }, 109),
        // { int r = 0; if (n > 0) { for (int i = 0; i < n; i = i + 1) r = r + (() => i)(); } return r; }: the variable of a for inside another statement
        ["a for's variable"] = (b =>
        {
            Local r = b.NewLocal("r", Int), i = b.NewLocal("i", Int);
            return b.Block(b.LocalDecl(r, K(b, 0)),
                b.If(b.Binary(BinaryOp.Greater, N(b), K(b, 0)), b.Block(
                    b.For([b.LocalDecl(i, K(b, 0))], b.Binary(BinaryOp.Less, Read(b, i), N(b)), b.Store(b.LocalAt(i), Add(b, Read(b, i), K(b, 1))),
                        b.Block(Set(b, r, Add(b, Read(b, r), Invoke(b, Returning(b, Read(b, i)))))))))
                , b.Return(Read(b, r)));
        }, 6),
        // { return (() => n * 2)(); }: a parameter, named as the body names it
        ["a parameter"] = (b => b.Block(b.Return(Invoke(b, Returning(b, b.Binary(BinaryOp.Multiply, N(b), K(b, 2)))))), 8),
        // { int x = 7; return Enumerable.ToArray(Enumerable.Select(Enumerable.Range(1, 1), (int p) => { int y = p + x; return (() => y + p + n)(); }))[0]; }: a lambda in a lambda reads its parameter, its local, and the method's parameter
        ["a nested lambda"] = (b =>
        {
            Local x = b.NewLocal("x", Int), y = b.NewLocal("y", Int);
            EmitExpr P() => b.Load(b.ParamAt(0, "p", Int));
            var outer = b.Lambda(null, [Parameter(b, "p", Int)], b.Block(
                b.LocalDecl(y, Add(b, P(), Read(b, x))),
                b.Return(Invoke(b, Returning(b, Add(b, Add(b, Read(b, y), P()), N(b)))))), FuncOfIntInt, isStatic: false);
            return b.Block(b.LocalDecl(x, K(b, 7)), b.Return(b.Load(b.ElementAt(b.Call(new MethodInstance(RuntimeRefs.Enumerable.ToArray, [Int]), null,
                b.Call(new MethodInstance(RuntimeRefs.Enumerable.Select, [Int, Int]), null, b.Call(RuntimeRefs.Enumerable.Range, null, K(b, 1), K(b, 1)), outer)), K(b, 0)))));
        }, 13),
        // { int x = 20; int F() { int y = n; { return (() => x + y + n)(); } } return F(); }: a lambda in a local function reads its local, the method's local and the method's parameter
        ["a local function's lambda"] = (b =>
        {
            Local x = b.NewLocal("x", Int), y = b.NewLocal("y", Int);
            var function = b.NewLocalFunction("F", Int);
            EmitExpr Enclosing() => b.Load(b.EnclosingParamAt(0, "n", Int));
            return b.Block(b.LocalDecl(x, K(b, 20)),
                b.LocalFunctionDecl(function, [], b.Block(b.LocalDecl(y, Enclosing()),
                    b.Block(b.Return(Invoke(b, Returning(b, Add(b, Add(b, Read(b, x), Read(b, y)), Enclosing()))))))),
                b.Return(b.CallLocal(function)));
        }, 28),
    };

    public static TheoryData<string, string> ProgramsAndWriters
    {
        get
        {
            var data = new TheoryData<string, string>();
            foreach (string program in s_programs.Keys)
                foreach (string writer in new[] { "srm", "cecil" }) data.Add(program, writer);
            return data;
        }
    }

    private static EmitModule Module(string program) =>
        Wrap(s_programs[program].Body, Int, isStatic: true, parameters: [new ParameterDecl("n", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]);

    private static EmitModule OfBody(Func<EmitBuilder, Block> body, EmitRefKind kind = EmitRefKind.None) =>
        Wrap(body, Int, isStatic: true, parameters: [new ParameterDecl("n", Int, Nullability.Oblivious, null, RefKind: kind) { Origin = EmitFamily.Display }]);

    private static byte[] Image(EmitModule module, string writer) =>
        Emitted.Write(Writers.Of(writer), IlEmitter.Emit(module, new BackendOptions("M.dll", "M", EditionInfo.Latest, EmitPdb: false))).Pe;

    [Theory]
    [MemberData(nameof(ProgramsAndWriters))]
    public void ALambda_ReadsTheVariableItNames(string program, string writer)
    {
        var module = Closures.Convert(Module(program));
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(PrintDeclared(module)));
        Emitted emitted = Emitted.Write(Writers.Of(writer), IlEmitter.Emit(module, new BackendOptions("M.dll", "M", EditionInfo.Latest, EmitPdb: false)));
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        Assert.Empty(IlUnstoredLocals.Find(emitted.Pe));
        emitted.Run(a => Assert.Equal(s_programs[program].Expected, (int)a.GetTypes().Single(t => t.Name == "Prog").GetMethod("Run")!.Invoke(null, [4])!));
    }

    /// <summary><c>int r = 0; for (int i = 0; (() =&gt; i + start)() &lt; 5; i = i + 1) r = r + 1; return r;</c> of an instance whose field <c>start</c> is 0 returns 5: the condition's lambda reads the
    /// for's variable and <c>this</c>, so the for's environment holds both.</summary>
    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void AForsCondition_WhoseLambdaReadsTheInstance_HoldsThis(string writer)
    {
        var self = new ModuleType("Prog");
        var module = Closures.Convert(Wrap(b =>
        {
            Local r = b.NewLocal("r", Int), i = b.NewLocal("i", Int);
            var start = b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "start", Int, false)));
            return b.Block(b.LocalDecl(r, K(b, 0)),
                b.For([b.LocalDecl(i, K(b, 0))], b.Binary(BinaryOp.Less, Invoke(b, Returning(b, Add(b, Read(b, i), start))), K(b, 5)), b.Store(b.LocalAt(i), Add(b, Read(b, i), K(b, 1))),
                    b.Block(Set(b, r, Add(b, Read(b, r), K(b, 1))))),
                b.Return(Read(b, r)));
        }, Int, fields: b => [FieldOf(b, "start", Int)]));
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(PrintDeclared(module)));
        Emitted emitted = Emitted.Write(Writers.Of(writer), IlEmitter.Emit(module, new BackendOptions("M.dll", "M", EditionInfo.Latest, EmitPdb: false)));
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        emitted.Run(a =>
        {
            Type prog = a.GetTypes().Single(t => t.Name == "Prog");
            Assert.Equal(5, (int)prog.GetMethod("Run")!.Invoke(Activator.CreateInstance(prog), [])!);
        });
    }

    /// <summary>The same trees without the conversion: the IL printer refuses the variable its body does not declare, in the product as here, and the checker reports it.</summary>
    [Theory]
    [MemberData(nameof(ProgramsAndWriters))]
    public void ATreeWithoutTheConversion_IsRefusedByTheIlPrinter_AndTheChecker(string program, string writer)
    {
        var module = Module(program);
        Assert.NotEmpty(EmitTreeChecker.Check(module));
        var refused = Assert.Throws<IlModelException>(() => Image(module, writer));
        Assert.Contains("is named in a body that does not declare it", refused.Message, StringComparison.Ordinal);
    }

    /// <summary>A lambda under 5,000 nested statements, deeper than the 1,500 levels of an EVALUATE of so many WHEN phrases, is converted: the pass has a stack of its own (<see cref="WiseOwl.Cobol.Frontend.Diagnostics.DeepStack"/>),
    /// where the caller's would overflow and end the process.</summary>
    [Fact]
    public void ALambdaUnderDeepNesting_IsConverted()
    {
        const int depth = 5_000;
        var module = OfBody(b =>
        {
            var x = b.NewLocal("x", Int);
            Block body = b.Block(b.LocalDecl(x, N(b)), b.Return(Invoke(b, Returning(b, Read(b, x)))));
            for (int i = 0; i < depth; i++) body = b.Block(b.If(b.Binary(BinaryOp.Greater, N(b), K(b, i)), body));
            return b.Block(body, b.Return(K(b, 0)));
        });
        var method = (MethodDecl)Closures.Convert(module).Declaration.Types.Single().Members.Single();
        var block = (Block)method.Body.Statements[0];
        for (int i = 0; i < depth; i++) block = Assert.IsType<Block>(Assert.IsType<If>(block.Statements.Single()).Then);
        Assert.IsType<DisplayClassDecl>(block.Statements.Single());
    }

    /// <summary>A module whose lambdas name nothing of the functions around them comes back as it is.</summary>
    [Fact]
    public void ALambdaThatCapturesNothing_LeavesTheBody()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Display);
        var body = b.Block(b.Return(Invoke(b, Returning(b, K(b, 3)))));
        Assert.Same(body, Closures.Convert(body));
    }

    /// <summary>What no environment stands over is refused where the tree is finished, for every back end, never left for one of them to print: a catch's variable, a pattern's designation, an out
    /// argument's variable, a by-reference parameter, a reference local, and an environment the emitter opened itself.</summary>
    [Theory]
    [InlineData("catch", "a catch declares")]
    [InlineData("pattern", "a pattern declares")]
    [InlineData("out", "an out argument declares")]
    [InlineData("reference parameter", "by-reference parameter 'n'")]
    [InlineData("reference local", "a reference, which none captures")]
    [InlineData("environment", "a closure environment, which this pass alone opens")]
    public void AVariableNoEnvironmentCanHold_IsRefused(string variable, string expected)
    {
        var module = variable switch
        {
            "catch" => OfBody(b =>
            {
                var caught = b.NewLocal("e", RuntimeRefs.Types.OverflowException);
                var read = b.Lambda(null, [], b.Block(b.Return(b.IsNull(Read(b, caught)))), new GenericInstance(RuntimeRefs.Types.Func_1, [Bool]), isStatic: false);
                return b.Block(b.Try(b.Block(), [b.Catch(RuntimeRefs.Types.OverflowException, caught, null, b.Block(b.Do(b.Call(RuntimeRefs.Func_1.Invoke.On(Bool), read))))]), b.Return(K(b, 0)));
            }),
            "pattern" => OfBody(b =>
            {
                var v = b.NewLocal("v", Int);
                return b.Block(b.If(b.IsPattern(N(b), b.VarPattern(), v), b.Block(b.Return(Invoke(b, Returning(b, Read(b, v)))))), b.Return(K(b, 0)));
            }),
            "out" => OfBody(b =>
            {
                var v = b.NewLocal("v", Int);
                var fill = b.NewLocalFunction("Fill", new PrimitiveType(Primitive.Void));
                return b.Block(b.Do(b.CallLocal(fill, b.OutDeclaration(v))), b.Return(Invoke(b, Returning(b, Read(b, v)))));
            }),
            "reference parameter" => OfBody(b => b.Block(b.Return(Invoke(b, Returning(b, N(b))))), EmitRefKind.Ref),
            "reference local" => OfBody(b =>
            {
                Local x = b.NewLocal("x", Int), r = b.NewLocal("r", new ByRefType(Int, EmitRefKind.Ref));
                return b.Block(b.LocalDecl(x, K(b, 1)), b.LocalDecl(r, b.AddressOf(b.LocalAt(x))), b.Return(Invoke(b, Returning(b, b.Load(b.DerefAt(Read(b, r)))))));
            }),
            "environment" => OfBody(b => b.Block(b.DisplayClass(b.NewEnvironment(), [], false, b.Block(b.Return(K(b, 0)))))),
            _ => throw new ArgumentOutOfRangeException(nameof(variable), variable, "no such variable"),
        };
        Assert.Contains(expected, Assert.Throws<InvalidOperationException>(() => Closures.Convert(module)).Message, StringComparison.Ordinal);
    }
}
