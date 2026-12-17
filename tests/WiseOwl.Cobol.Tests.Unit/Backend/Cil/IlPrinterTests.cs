// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Printing;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ THE IL PRINTER PRINTS THE EMIT TREE: a module built of tree nodes, printed by <see cref="IlPrinter"/>, written by each IL writer, verified by
/// ILVerify and run. The values are what the C# the tree prints computes. Two carried rules are pinned by their IL: a statement after an unconditional transfer is not printed
/// (C# warns CS0162 and emits none) and an identity conversion of a <c>float</c> or <c>double</c> rounds to its precision
/// with <c>conv.r4</c>/<c>conv.r8</c> (ECMA-334 clause 12.9.7: an explicit cast to the operand's own floating type narrows an extended-precision value).
/// </summary>
public sealed class IlPrinterTests
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Single = new(Primitive.Single);

    private static EmitModule Probe()
    {
        var acc = new Local(0, "acc", Int);
        var i = new Local(1, "i", Int);
        var n = new ParamPlace(0, "n", Int);
        EmitExpr L(Local l) => new Load(new LocalPlace(l));
        EmitStmt Set(Local l, EmitExpr v) => new ExprStmt(new WiseOwl.Cobol.Lowering.Tree.Store(new LocalPlace(l), v));
        Constant K(int v) => new(Int, v);
        EmitExpr Add(EmitExpr a, EmitExpr b) => new Binary(BinaryOp.Add, a, b, false);

        var loop = new While(new Binary(BinaryOp.Less, L(i), new Load(n), false), new Block([
            new Switch(L(i), [
                new SwitchSection([0], new Block([Set(acc, Add(L(acc), K(10)))])),
                new SwitchSection([1, 2], new Block([Set(acc, Add(L(acc), K(1)))])),
            ], new Block([Set(acc, Add(L(acc), K(100)))])),
            Set(i, Add(L(i), K(1))),
        ]));
        var run = new MethodDecl("Run", [new ParameterDecl("n", Int, Nullability.Oblivious, null)], Int, Nullability.Oblivious, true, Visibility.Public, new Block([
            new LocalDecl(acc, K(0)),
            new LocalDecl(i, K(0)),
            loop,
            new Try(new Block([Set(acc, new Binary(BinaryOp.Multiply, L(acc), K(2), false))]), [], new Block([Set(acc, Add(L(acc), K(1)))])),
            new Return(L(acc)),
            Set(acc, K(999)),   // unreachable: never printed
        ]), []);
        var f = new ParamPlace(0, "f", Single);
        var round = new MethodDecl("Round", [new ParameterDecl("f", Single, Nullability.Oblivious, null)], Single, Nullability.Oblivious, true, Visibility.Public, new Block([
            new Return(new Conversion(new Binary(BinaryOp.Multiply, new Load(f), new Load(f), false), Single, ConversionKind.Identity, false, null)),
        ]), []);
        // for (int k = 1, last = n; k <= last; k = k + 1) total = total + k;  (a for of two declarators, kb/Work PB6894)
        var total = new Local(0, "total", Int);
        var k = new Local(1, "k", Int);
        var last = new Local(2, "last", Int);
        var sum = new MethodDecl("Sum", [new ParameterDecl("n", Int, Nullability.Oblivious, null)], Int, Nullability.Oblivious, true, Visibility.Public, new Block([
            new LocalDecl(total, K(0)),
            new For([new LocalDecl(k, K(1)), new LocalDecl(last, new Load(n))], new Binary(BinaryOp.LessOrEqual, L(k), L(last), false), new WiseOwl.Cobol.Lowering.Tree.Store(new LocalPlace(k), Add(L(k), K(1))),
                new Block([Set(total, Add(L(total), L(k)))])),
            new Return(L(total)),
        ]), []);
        // n + 1 is var v ? v + v : 0, and n is var w: a var pattern's capture (kb/Work PB7244, rule B16), the subject read once into the designation
        var v = new Local(0, "v", Int);
        var twice = new MethodDecl("Twice", [new ParameterDecl("n", Int, Nullability.Oblivious, null)], Int, Nullability.Oblivious, true, Visibility.Public, new Block([
            new Return(new Conditional(new IsPattern(Add(new Load(n), K(1)), new VarPattern(), v), Add(L(v), L(v)), K(0))),
        ]), []);
        var w = new Local(0, "w", Int);
        var holds = new MethodDecl("Holds", [new ParameterDecl("n", Int, Nullability.Oblivious, null)], new PrimitiveType(Primitive.Boolean), Nullability.Oblivious, true,
            Visibility.Public, new Block([new Return(new IsPattern(new Load(n), new VarPattern(), w))]), []);
        // try { throw new OverflowException(); } catch (OverflowException e) when (n > 0) { r = 1; } catch (OverflowException) { r = 2; } return r;
        // the catch filter the size error statements of the arithmetic family use (kb/Work PB7251): a filtered handler, then an unfiltered one of the same type
        var invalid = RuntimeRefs.Types.OverflowException;
        var r = new Local(0, "r", Int);
        var caught = new Local(1, "e", invalid);
        var filtered = new MethodDecl("Filtered", [new ParameterDecl("n", Int, Nullability.Oblivious, null)], Int, Nullability.Oblivious, true, Visibility.Public, new Block([
            new LocalDecl(r, K(0)),
            new Try(new Block([new Throw(new New(new CtorRef(invalid, []), []))]),
                [new CatchClause(invalid, caught, new Binary(BinaryOp.Greater, new Load(n), K(0), false), new Block([Set(r, K(1))])),
                 new CatchClause(invalid, null, null, new Block([Set(r, K(2))]))], null),
            new Return(L(r)),
        ]), []);
        // if (m is { } t) return t + 1; return -1;  over an int?: the empty property pattern of a Nullable<T> tests HasValue and stores the T (§2023 has no say: a C# test form the tree states)
        var nullableInt = new GenericInstance(RuntimeRefs.Types.Nullable_1, [Int]);
        var held = new Local(0, "t", Int);
        var present = new MethodDecl("Present", [new ParameterDecl("m", nullableInt, Nullability.Oblivious, null)], Int, Nullability.Oblivious, true, Visibility.Public, new Block([
            new If(new IsPattern(new Load(new ParamPlace(0, "m", nullableInt)), new PropertyPattern([]), held), new Block([new Return(Add(L(held), K(1)))]), null),
            new Return(K(-1)),
        ]), []);
        // an instance method as a delegate bound to this (kb/Work PB6977): Func<int> Bind() => Seven;, the receiver, ldftn, newobj
        var counter = new ModuleType("Counter");
        var funcOfInt = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`1", 1)), [Int]);
        // Func<int> LastOfLoop() { Func<int> made = null; for (int j = 0; j < 3; j = j + 1) made = () => j * 10; return made; }  a for's environment (For.Environment, ECMA-334
        // §13.9.4): j is one variable for the whole loop, a field of an environment made at the for's entry, so the last lambda made reads the j the loop left, 3
        var made = new Local(0, "made", funcOfInt);
        var j = new Local(1, "j", Int);
        var loopOf = new MethodDecl("LastOfLoop", [], funcOfInt, Nullability.Oblivious, true, Visibility.Public, new Block([
            new LocalDecl(made, new DefaultValue(funcOfInt)),
            new For([new LocalDecl(j, K(0))], new Binary(BinaryOp.Less, new Load(new CapturedPlace(3, j)), K(3), false),
                new WiseOwl.Cobol.Lowering.Tree.Store(new CapturedPlace(3, j), Add(new Load(new CapturedPlace(3, j)), K(1))),
                new Block([Set(made, new Lambda(3, [], new Block([new Return(new Binary(BinaryOp.Multiply, new Load(new CapturedPlace(3, j)), K(10), false))]), funcOfInt, false))])) { Environment = 3 },
            new Return(L(made)),
        ]), []);
        var type = new TypeDecl("Probe", TypeDeclKind.StaticClass, Visibility.Public, [], [run, round, sum, twice, holds, filtered, present, loopOf], []);
        var seven = new MethodDecl("Seven", [], Int, Nullability.Oblivious, false, Visibility.Private, new Block([new Return(K(7))]), []);
        var bind = new MethodDecl("Bind", [], funcOfInt, Nullability.Oblivious, false, Visibility.Public, new Block([
            new Return(new MethodGroup(new MethodRef(counter, "Seven", [], Int, false, 0), funcOfInt, new Load(new ThisPlace(counter)))),
        ]), []);
        // Func<int> Capture() => () => Seven();  a lambda that captures this: the printer binds its method to the instance
        var capture = new MethodDecl("Capture", [], funcOfInt, Nullability.Oblivious, false, Visibility.Public, new Block([
            new Return(new Lambda(null, [], new Block([new Return(new Call(new MethodRef(counter, "Seven", [], Int, false, 0), new Load(new ThisPlace(counter)), []))]), funcOfInt, false)),
        ]), []);
        // Func<int, Func<int, int>> Adder(int seed) { int bias; bias = seed; return x => y => x + y + bias + Seven(); }  closures (kb/Work PB7251, rule B18): the outer
        // environment holds bias and this; the outer lambda's own parameter x is captured by an environment made at its entry, which the inner lambda reaches with the outer
        // one's bias and this through the enclosing-environment field
        var funcOfIntInt = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, Int]);
        var funcOfIntFunc = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, funcOfIntInt]);
        var bias = new Local(10, "bias", Int);
        var x = new Local(11, "x", Int);
        var inner = new Lambda(2, [new ParameterDecl("y", Int, Nullability.Oblivious, null)], new Block([new Return(Add(Add(Add(
            new Load(new CapturedPlace(2, x)), new Load(new ParamPlace(0, "y", Int))), new Load(new CapturedPlace(1, bias))),
            new Call(new MethodRef(counter, "Seven", [], Int, false, 0), new Load(new ThisPlace(counter)), [])))]), funcOfIntInt, false);
        var outer = new Lambda(1, [new ParameterDecl("x", Int, Nullability.Oblivious, null)], new Block([
            new DisplayClassDecl(2, [], false, new Block([new Return(inner)])) { Parameters = [new CapturedParameter(0, x)] },
        ]), funcOfIntFunc, false);
        var adder = new MethodDecl("Adder", [new ParameterDecl("seed", Int, Nullability.Oblivious, null)], funcOfIntFunc, Nullability.Oblivious, false, Visibility.Public, new Block([
            new DisplayClassDecl(1, [bias], true, new Block([
                new ExprStmt(new WiseOwl.Cobol.Lowering.Tree.Store(new CapturedPlace(1, bias), new Load(new ParamPlace(0, "seed", Int)))),
                new Return(outer),
            ])),
        ]), []);
        var bound = new TypeDecl("Counter", TypeDeclKind.SealedClass, Visibility.Public, [], [seven, bind, capture, adder], []);
        return new EmitModule([], new ModuleDecl("IlPrinterProbe", [type, bound], []));
    }

    private static Emitted Print(string writer) =>
        Emitted.Write(Writers.Of(writer), IlPrinter.Print(Probe(), new BackendOptions("IlPrinterProbe.dll", "IlPrinterProbe", EditionInfo.Latest, EmitPdb: false)));

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void PrintedModule_Verifies_AndComputesWhatTheTreeSays(string writer)
    {
        Emitted emitted = Print(writer);
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        emitted.Run(a =>
        {
            Type probe = a.GetTypes().Single(t => t.Name == "Probe");
            int Run(int n) => (int)probe.GetMethod("Run")!.Invoke(null, [n])!;
            Assert.Equal(1, Run(0));       // (0 * 2) + 1
            Assert.Equal(225, Run(4));     // (10 + 1 + 1 + 100) * 2 + 1
            Assert.Equal(0.25f, (float)probe.GetMethod("Round")!.Invoke(null, [0.5f])!);
            Assert.Equal(10, (int)probe.GetMethod("Sum")!.Invoke(null, [4])!);   // 1 + 2 + 3 + 4: both declarators initialized before the first test
            Assert.Equal(0, (int)probe.GetMethod("Sum")!.Invoke(null, [0])!);
            Assert.Equal(10, (int)probe.GetMethod("Twice")!.Invoke(null, [4])!);   // (4 + 1) captured once, read twice
            Assert.True((bool)probe.GetMethod("Holds")!.Invoke(null, [4])!);      // a var pattern always matches
            Assert.Equal(1, (int)probe.GetMethod("Filtered")!.Invoke(null, [3])!);    // the filter holds: the first handler
            Assert.Equal(2, (int)probe.GetMethod("Filtered")!.Invoke(null, [0])!);    // the filter declines: the next handler of the type
            Type counter = a.GetTypes().Single(t => t.Name == "Counter");
            var bound = (Func<int>)counter.GetMethod("Bind")!.Invoke(Activator.CreateInstance(counter), [])!;
            Assert.Equal(7, bound());   // the delegate binds the instance method itself
            Assert.Equal(7, ((Func<int>)counter.GetMethod("Capture")!.Invoke(Activator.CreateInstance(counter), [])!)());   // the lambda reaches this
            var adder = (Func<int, Func<int, int>>)counter.GetMethod("Adder")!.Invoke(Activator.CreateInstance(counter), [5])!;
            Func<int, int> fromTen = adder(10);
            Assert.Equal(42, fromTen(20));       // x 10 + y 20 + bias 5 + Seven() 7: each environment's variable, and this through the outer one
            Assert.Equal(15, adder(1)(2));       // a second call of the outer lambda makes a second environment for its x: 1 + 2 + 5 + 7
            Assert.Equal(43, fromTen(21));       // the first environment is untouched by the second
            Assert.Equal(30, ((Func<int>)probe.GetMethod("LastOfLoop")!.Invoke(null, [])!)());   // the loop's one j, as the loop left it
            Assert.Equal(6, (int)probe.GetMethod("Present")!.Invoke(null, [5])!);      // a present int? stores its value
            Assert.Equal(-1, (int)probe.GetMethod("Present")!.Invoke(null, new object?[] { null })!);   // an absent one skips the arm
        });
    }

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void UnreachableStatement_IsNotPrinted_AndIdentityFloat_RoundsWithConvR4(string writer)
    {
        string view = Print(writer).View;
        Assert.DoesNotContain("999", view, StringComparison.Ordinal);
        Assert.Contains("conv.r4", view, StringComparison.Ordinal);
    }
}
