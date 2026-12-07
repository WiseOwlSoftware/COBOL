// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The tree checker (kb/Work PB6848; the plan's section 3, D7). The sound sample is clean; each rule the checker states is red on a tree that breaks exactly that rule,
/// and the finding names the family that built the node and the COBOL statement it lies in.
/// </summary>
public sealed class EmitTreeCheckerTests
{
    private static ImmutableArray<EmitTreeFinding> Findings(EmitModule module) => EmitTreeChecker.Check(module);

    private static void AssertFinding(EmitModule module, string fragment)
    {
        var findings = Findings(module);
        Assert.True(findings.Any(f => f.Message.Contains(fragment, StringComparison.Ordinal)),
            $"expected a finding containing '{fragment}', got: {string.Join(" | ", findings)}");
    }

    [Fact]
    public void TheSoundSample_IsClean_AndTheThrowingModeAgrees()
    {
        Assert.Empty(Findings(Sound()));
        EmitTreeChecker.CheckOrThrow(Sound());
    }

    [Fact]
    public void TheThrowingMode_NamesEveryFinding()
    {
        var module = Wrap(b => b.Block(b.Return(b.Constant(Int, 1))));    // a void method returning a value
        var thrown = Assert.Throws<EmitTreeCheckException>(() => EmitTreeChecker.CheckOrThrow(module));
        Assert.Contains("void method has a value", thrown.Message, StringComparison.Ordinal);
        Assert.NotEmpty(thrown.Findings);
    }

    [Fact]
    public void AFinding_NamesTheFamilyAndTheStatementItLiesIn()
    {
        var module = Wrap(b => b.Block(b.Statement(Span, b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Int, 5)))))), family: EmitFamily.Move);
        var finding = Assert.Single(Findings(module));
        Assert.Equal(EmitFamily.Move, finding.Family);
        Assert.Equal(Span, finding.Span);
        Assert.Equal("Prog.Run", finding.Where);
        Assert.Contains("argument 1 of 'WriteLine' is int, expected string", finding.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void ANodeBuiltByHand_HasNoFamily()
    {
        var module = Sound();
        var handBuilt = new Constant(Int, 1);
        var broken = module with { Units = [new EmitUnit("u", new ExprStmt(handBuilt) { Origin = EmitFamily.Display })] };
        AssertFinding(broken, "built outside every EmitBuilder.Family scope");
    }

    [Fact]
    public void AModuleTypeThatIsNotDeclared_IsRefused()
    {
        AssertFinding(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("m", new ModuleType("Nowhere"))))), "declares no type 'Nowhere'");
    }

    [Fact]
    public void TwoTypesOfOneName_AreRefused()
    {
        var module = Wrap(b => b.Block(), extraTypes: b => [b.Stamp(new TypeDecl("Other", TypeDeclKind.Class, Visibility.Public, TypeModifiers.None, null, [], [], [], [], [], [], [], [], Synthesis.None))]);
        // A nested type is qualified by its outer one, Prog.Other, and is no clash; the duplicate is two top-level types. (A nested type named as its outer
        // type is rule D17, EmitDeclarationRulesTests.)
        Assert.Empty(Findings(module));
        var twice = module with { Declaration = module.Declaration with { Types = [module.Declaration.Types[0], module.Declaration.Types[0]] } };
        AssertFinding(twice, "two types of the module have this name");
    }

    // ── calls, stores and conversions ────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void ACallWhoseArgumentTypeDiffersFromTheParameter_IsRefused()
        => AssertFinding(Wrap(b => b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Int, 5))))), "argument 1 of 'WriteLine' is int, expected string");

    [Fact]
    public void ACallWithTheWrongArgumentCount_IsRefused()
        => AssertFinding(Wrap(b => b.Block(b.Do(b.Call(WriteLine, null)))), "takes 1 argument(s), 0 given");

    [Fact]
    public void AStaticCallOnAReceiver_AndAnInstanceCallWithout_AreRefused()
    {
        AssertFinding(Wrap(b => b.Block(b.Do(b.Call(WriteLine, b.Constant(Str, "x"), b.Constant(Str, "y"))))), "static method 'WriteLine' is called on a receiver");
        var instance = WriteLine with { IsStatic = false };
        AssertFinding(Wrap(b => b.Block(b.Do(b.Call(instance, null, b.Constant(Str, "y"))))), "instance method 'WriteLine' has no receiver");
    }

    [Fact]
    public void ByRefParameters_TakeByRefArguments_OfTheSameElement()
    {
        var tryParse = new MethodRef(Int, "TryParse", [Str, new ByRefType(Int, EmitRefKind.Out)], Bool, true, 0);
        var module = Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), b.Do(b.Call(tryParse, null, b.Constant(Str, "7"), b.AddressOf(b.LocalAt(v), EmitRefKind.Out))), b.Do(b.Store(b.LocalAt(v), b.Load(b.LocalAt(v)))));
        });
        Assert.Empty(Findings(module));
        AssertFinding(Wrap(b => b.Block(b.Do(b.Call(tryParse, null, b.Constant(Str, "7"), b.Constant(Int, 1))))), "argument 2 of 'TryParse' is int, the parameter is out int");
    }

    [Fact]
    public void AStoreOfTheWrongType_IsRefused()
        => AssertFinding(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("s", Str), b.Constant(Int, 1)))), "the initializer of local 's' is int, expected string");

    [Fact]
    public void AVoidExpressionAsAValue_IsRefused()
        => AssertFinding(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("s", VoidT), b.Call(WriteLine, null, b.Constant(Str, "x"))))), "a void expression is used as a value");

    [Fact]
    public void TheGenericParametersOfASignature_AreSubstituted()
    {
        var listOfInt = new GenericInstance(new RuntimeType(new TypeRef("System.Collections", "System.Collections.Generic", "List`1", 1)), [Int]);
        var add = new MethodRef(listOfInt, "Add", [new GenericParameter(0, GenericOwner.Type)], VoidT, false, 0);
        var ctor = new CtorRef(listOfInt, []);
        Assert.Empty(Findings(Wrap(b =>
        {
            var l = b.NewLocal("l", listOfInt);
            return b.Block(b.LocalDecl(l, b.New(ctor)), b.Do(b.Call(add, b.Load(b.LocalAt(l)), b.Constant(Int, 1))));
        })));
        AssertFinding(Wrap(b =>
        {
            var l = b.NewLocal("l", listOfInt);
            return b.Block(b.LocalDecl(l, b.New(ctor)), b.Do(b.Call(add, b.Load(b.LocalAt(l)), b.Constant(Str, "no"))));
        }), "argument 1 of 'Add' is string, expected int");
    }

    [Fact]
    public void AGenericMethod_NeedsItsTypeArguments()
    {
        var empty = new MethodRef(new RuntimeType(new TypeRef("System.Runtime", "System", "Array", 0)), "Empty", [], new ArrayType(new GenericParameter(0, GenericOwner.Method)), true, 1);
        AssertFinding(Wrap(b => b.Block(b.Do(b.Call(empty, null)))), "generic method 'Empty' is called without its type arguments");
        Assert.Empty(Findings(Wrap(b => b.Block(b.Do(b.Call(new MethodInstance(empty, [Int]), null))))));
        AssertFinding(Wrap(b => b.Block(b.Do(b.Call(new MethodInstance(empty, [Int, Str]), null)))), "1 type parameter(s), 2 given");
    }

    [Theory]
    [InlineData(ConversionKind.Identity, "an identity conversion is long, expected int")]
    [InlineData(ConversionKind.NumericWiden, "a widening conversion from long to int, which C# does not convert implicitly")]
    [InlineData(ConversionKind.NumericNarrowChecked, null)]
    [InlineData(ConversionKind.Box, "a box of long")]
    public void AConversion_HasTheOperandsItsKindStates(ConversionKind kind, string? expected)
    {
        // long -> int is identity only when the types are equal, a narrowing and never a widening; box wants a value type.
        var module = Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Long, 1L), Int, kind))));
        if (expected is null) { Assert.Empty(Findings(module)); return; }
        if (kind == ConversionKind.Box)
        {
            module = Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Str, "s"), Obj, kind))));
            expected = "a box of string, which is a reference";
        }
        AssertFinding(module, expected);
    }

    [Fact]
    public void AUserDefinedConversion_NamesAnOperatorOfTheRightSignature()
    {
        var widen = new MethodRef(new PrimitiveType(Primitive.Int128), "op_Implicit", [Long], new PrimitiveType(Primitive.Int128), true, 0);
        var wide = new PrimitiveType(Primitive.Int128);
        Assert.Empty(Findings(Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Long, 1L), wide, ConversionKind.UserDefined, isImplicit: true, userMethod: widen))))));
        AssertFinding(Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Long, 1L), wide, ConversionKind.UserDefined)))), "names no operator");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Int, 1), wide, ConversionKind.UserDefined, userMethod: widen)))), "the operand of 'op_Implicit' is int, expected long");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Long, 1L), Int, ConversionKind.NumericWiden, userMethod: widen)))), "names an operator");
    }

    [Fact]
    public void ANarrowingOrUnboxingConversion_CannotBeImplicit()
        => AssertFinding(Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Long, 1L), Int, ConversionKind.NumericNarrowChecked, isImplicit: true)))), "cannot be implicit");

    [Fact]
    public void OperatorsWorkOnPrimitives_OfOneType()
    {
        AssertFinding(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.Add, b.Constant(Int, 1), b.Constant(Long, 1L))))), "the operands are one type");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.Add, b.Constant(new PrimitiveType(Primitive.Int128), (Int128)1), b.Constant(new PrimitiveType(Primitive.Int128), (Int128)2))))),
            "an operator works on primitives only");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.ShiftLeft, b.Constant(Int, 1), b.Constant(Long, 1L))))), "needs an integral left operand and an int count");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.Divide, b.Constant(Int, 1), b.Constant(Int, 1), isChecked: true)))), "has no checked form");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Unary(UnaryOp.Not, b.Constant(Int, 1))))), "no operator of the tree takes it");
        AssertFinding(Wrap(b => b.Block(b.If(b.Constant(Int, 1), b.Block()))), "an if's condition is int, expected bool");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Logical(LogicalOp.AndAlso, b.Constant(Bool, true), b.Constant(Int, 1))))), "the right of AndAlso is int, expected bool");
        Assert.Empty(Findings(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.Equal, b.Constant(Int, 1), b.Constant(Int, 1)))))));
    }

    [Fact]
    public void ConstantsHoldTheirTypesValue()
        => AssertFinding(Wrap(b => b.Block(b.Do(b.Constant(Int, "one")))), "a constant of type int holds a String");

    // ── places ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void Places_AreUsedAsTheirKindsState()
    {
        var instanceField = new FieldRef(Self, "count", Int, false);
        var staticField = new FieldRef(Self, "total", Int, true);
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.FieldAt(null, instanceField)))), isStatic: false), "instance field 'count' has no instance");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), staticField))))), "static field 'total' is accessed through an instance");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.ThisAt(Self)))), isStatic: true), "this is used where there is no instance");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.ParamAt(3, Int))))), "parameter 3 does not exist");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.ElementAt(b.Constant(Int, 1), b.Constant(Int, 0)))))), "an element of a value that is no array");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.DerefAt(b.Constant(Int, 1)))))), "a dereference of a value that is no by-ref");
        Assert.Empty(Findings(Wrap(b => b.Block(b.Do(b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), instanceField)))), isStatic: false)));
        Assert.Empty(Findings(Wrap(b => b.Block(b.Do(b.Load(b.ParamAt(0, Int)))), parameters: [new ParameterDecl("p", Int, Nullability.Oblivious, EmitRefKind.None, null) { Origin = EmitFamily.Display }])));
    }

    // ── locals and definite assignment ───────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void ALocal_IsReadOnlyAfterItIsDefinitelyAssigned()
    {
        AssertFinding(Wrap(b => { var v = b.NewLocal("v", Int); return b.Block(b.LocalDecl(v), b.Do(b.Load(b.LocalAt(v)))); }), "'v' is read before it is definitely assigned");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), b.If(b.Constant(Bool, true), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))))), b.Do(b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), b.While(b.Constant(Bool, true), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))))), b.Do(b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), b.Do(b.Logical(LogicalOp.AndAlso, b.Constant(Bool, false), b.Binary(BinaryOp.Equal, b.Store(b.LocalAt(v), b.Constant(Int, 1)), b.Constant(Int, 1)))),
                b.Do(b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
        Assert.Empty(Findings(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v),
                b.If(b.Constant(Bool, true), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1)))), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 2))))),
                b.Do(b.Load(b.LocalAt(v))));
        })));
    }

    [Fact]
    public void ALocalAssignedBeforeAForwardGoto_IsAssignedAtTheLabel_AndOneAssignedAfterIsNot()
    {
        Assert.Empty(Findings(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            var done = b.NewLabel("done");
            return b.Block(b.LocalDecl(v), b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))), b.If(b.Constant(Bool, true), b.Block(b.Goto(done))), b.Label(done), b.Do(b.Load(b.LocalAt(v))));
        })));
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            var done = b.NewLabel("done");
            return b.Block(b.LocalDecl(v), b.If(b.Constant(Bool, true), b.Block(b.Goto(done))), b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))), b.Label(done), b.Do(b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
    }

    [Fact]
    public void ALocalUsedOutsideItsDeclaration_OrDeclaredTwice_IsRefused()
    {
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.LocalAt(b.NewLocal("ghost", Int)))))), "'ghost' is used outside the scope that declares it");
        AssertFinding(Wrap(b => { var v = b.NewLocal("v", Int); return b.Block(b.LocalDecl(v, b.Constant(Int, 1)), b.LocalDecl(v, b.Constant(Int, 1))); }), "local 'v' is declared twice");
    }

    // ── control flow ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void AGoto_NamesALabelOfAnEnclosingBlock_OfItsOwnBody()
    {
        AssertFinding(Wrap(b => b.Block(b.Goto(b.NewLabel("nowhere")))), "goto 'nowhere' names no label of an enclosing block");
        // A label in a sibling block is not enclosing: control cannot jump into a block.
        AssertFinding(Wrap(b =>
        {
            var inner = b.NewLabel("inner");
            return b.Block(b.If(b.Constant(Bool, true), b.Block(b.Label(inner))), b.Goto(inner));
        }), "goto 'inner' names no label of an enclosing block");
        AssertFinding(Wrap(b => { var l = b.NewLabel("l"); return b.Block(b.Label(l), b.Label(l)); }), "label 'l' is declared twice");
    }

    [Fact]
    public void AGotoOrReturnOutOfAFinally_IsRefused()
    {
        AssertFinding(Wrap(b =>
        {
            var l = b.NewLabel("out");
            return b.Block(b.Try(b.Block(), [], b.Block(b.Goto(l))), b.Label(l));
        }), "goto 'out' leaves a finally block");
        AssertFinding(Wrap(b => b.Block(b.Try(b.Block(), [], b.Block(b.Return())))), "a return leaves a finally block");
        // A goto out of the try body to an enclosing label is the one leaving jump the IL printer prints as leave.
        Assert.Empty(Findings(Wrap(b => { var l = b.NewLabel("out"); return b.Block(b.Try(b.Block(b.Goto(l)), [], b.Block()), b.Label(l)); })));
    }

    [Fact]
    public void AReturn_MatchesItsMethodsReturnType()
    {
        AssertFinding(Wrap(b => b.Block(b.Return()), ret: Int), "a return of a method returning int has no value");
        AssertFinding(Wrap(b => b.Block(b.Return(b.Constant(Str, "s"))), ret: Int), "the returned value is string, expected int");
        Assert.Empty(Findings(Wrap(b => b.Block(b.Return(b.Constant(Int, 1))), ret: Int)));
    }

    [Fact]
    public void ARethrow_LiesInACatch_AndATryHasACatchOrAFinally()
    {
        AssertFinding(Wrap(b => b.Block(b.Rethrow())), "a rethrow outside a catch");
        AssertFinding(Wrap(b => b.Block(b.Try(b.Block(), [], null))), "a try with neither a catch nor a finally");
        AssertFinding(Wrap(b => b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, null, b.Constant(Int, 1), b.Block())]))), "a catch filter is int, expected bool");
    }

    [Fact]
    public void ASwitch_HasAnIntValue_AndNoCaseTwice()
    {
        AssertFinding(Wrap(b => b.Block(b.Switch(b.Constant(Str, "s"), []))), "a switch's value is string, expected int");
        AssertFinding(Wrap(b => b.Block(b.Switch(b.Constant(Int, 1), [b.Section([1], b.Block()), b.Section([2, 1], b.Block())]))), "case 1 appears in two sections");
        AssertFinding(Wrap(b => b.Block(b.StringSwitch(b.Constant(Int, 1), []))), "a string switch's value is int, expected string");
        AssertFinding(Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection(["a"], b.Block()), b.StringSection(["a"], b.Block())]))), "case \"a\" appears in two sections");
    }

    [Fact]
    public void AMethodHasABody_UnlessAbstract()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        var bodiless = b.Stamp(new MethodDecl("M", [], VoidT, Nullability.Oblivious, MethodModifiers.None, Visibility.Public, [], null, null, []));
        var abstractWithBody = b.Stamp(new MethodDecl("N", [], VoidT, Nullability.Oblivious, MethodModifiers.Abstract, Visibility.Public, [], null, b.Block(), []));
        var type = b.Stamp(new TypeDecl("C", TypeDeclKind.Class, Visibility.Public, TypeModifiers.None, null, [], [], [], [bodiless, abstractWithBody], [], [], [], [], Synthesis.None));
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [type], [])));
        AssertFinding(module, "a method that is not abstract has no body");
        AssertFinding(module, "an abstract method has a body");
    }

    // ── closures ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void ACapturedVariable_IsReachedOnlyThroughItsEnvironment()
    {
        AssertFinding(Wrap(b => b.Block(b.Do(b.Load(b.Captured(b.NewEnvironment(), b.NewLocal("c", Int)))))), "closure environment 0 is not in scope");
        AssertFinding(Wrap(b =>
        {
            int env = b.NewEnvironment();
            var held = b.NewLocal("held", Int);
            return b.Block(b.DisplayClass(env, [held], false, b.Block(b.Do(b.Load(b.Captured(env, b.NewLocal("other", Int)))))));
        }), "does not hold variable 'other'");
        // The environment ends with its scope.
        AssertFinding(Wrap(b =>
        {
            int env = b.NewEnvironment();
            var held = b.NewLocal("held", Int);
            return b.Block(b.DisplayClass(env, [held], false, b.Block()), b.Do(b.Load(b.Captured(env, held))));
        }), "closure environment 0 is not in scope");
    }

    [Fact]
    public void ALambda_IsItsOwnBody_AndAStaticOneCapturesNothing()
    {
        // A lambda reads an outer local only through its environment.
        AssertFinding(Wrap(b =>
        {
            var outer = b.NewLocal("outer", Int);
            var f = b.NewLocal("f", FuncOfInt);
            return b.Block(b.LocalDecl(outer, b.Constant(Int, 1)),
                b.LocalDecl(f, b.Lambda(null, [], b.Block(b.Return(b.Load(b.LocalAt(outer)))), FuncOfInt, isStatic: true)));
        }), "'outer' is used outside the scope that declares it");
        AssertFinding(Wrap(b =>
        {
            int env = b.NewEnvironment();
            return b.Block(b.DisplayClass(env, [], false, b.Block(b.Do(b.Lambda(env, [], b.Block(), FuncOfInt, isStatic: true)))));
        }), "a static lambda captures an environment");
        // A label is not visible across a lambda.
        AssertFinding(Wrap(b =>
        {
            var l = b.NewLabel("l");
            return b.Block(b.Label(l), b.Do(b.Lambda(null, [], b.Block(b.Goto(l)), FuncOfInt, isStatic: true)));
        }), "goto 'l' names no label of an enclosing block");
    }

    // ── operator result types, scopes, totality, constants, signatures (kb/Work PB6848 review round 1) ────────────────────────────────────────

    private static readonly EmitType ByteT = new PrimitiveType(Primitive.Byte);
    private static readonly EmitType UIntT = new PrimitiveType(Primitive.UInt32);
    private static readonly EmitType DoubleT = new PrimitiveType(Primitive.Double);

    /// <summary>R1-1: <c>byte + byte</c> is an <c>int</c> (both C# and the CLI promote), so storing it into a <c>byte</c> without a narrowing conversion is a finding, and the
    /// node's own type says <c>int</c>.</summary>
    [Fact]
    public void AByteSum_IsAnInt_SoItsStoreIntoAByte_NeedsANarrowingConversion()
    {
        static EmitModule Sum(Func<EmitBuilder, EmitExpr, EmitExpr> stored) => Wrap(b =>
        {
            var (x, a, c) = (b.NewLocal("x", ByteT), b.NewLocal("a", ByteT), b.NewLocal("c", ByteT));
            var sum = b.Binary(BinaryOp.Add, b.Load(b.LocalAt(a)), b.Load(b.LocalAt(c)));
            Assert.Equal(new PrimitiveType(Primitive.Int32), sum.Type);
            return b.Block(b.LocalDecl(a, b.Constant(ByteT, (byte)1)), b.LocalDecl(c, b.Constant(ByteT, (byte)2)), b.LocalDecl(x),
                b.Do(b.Store(b.LocalAt(x), stored(b, sum))));
        });
        AssertFinding(Sum((_, sum) => sum), "the value stored is int, expected byte");
        Assert.Empty(Findings(Sum((b, sum) => b.Convert(sum, ByteT, ConversionKind.NumericNarrowUnchecked))));
        Assert.Empty(Findings(Sum((b, sum) => b.Convert(sum, ByteT, ConversionKind.NumericNarrowChecked))));
        // Unary promotion too: the negation of a byte is an int.
        AssertFinding(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("y", ByteT), b.Unary(UnaryOp.Negate, b.Constant(ByteT, (byte)1))))), "the initializer of local 'y' is int, expected byte");
    }

    /// <summary>R1-1: the pairs on which C# and the CLI disagree are refused, so the lowering states the widening: <c>-uint</c> (C# long, CLI int32), <c>byte + uint</c>
    /// (C# converts the byte to uint), and a checked float operation (no <c>add.ovf</c> of a float).</summary>
    [Fact]
    public void TheOperatorsCSharpAndTheCliDisagreeOn_AreRefused()
    {
        AssertFinding(Wrap(b => b.Block(b.Do(b.Unary(UnaryOp.Negate, b.Constant(UIntT, 1u))))), "Negate of uint: no operator of the tree takes it");
        Assert.Empty(Findings(Wrap(b => b.Block(b.Do(b.Unary(UnaryOp.Negate, b.Convert(b.Constant(UIntT, 1u), Long, ConversionKind.NumericWiden, isImplicit: true)))))));
        AssertFinding(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.Add, b.Constant(ByteT, (byte)1), b.Constant(UIntT, 1u))))), "the operands are one type after promotion");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.Add, b.Constant(DoubleT, 1d), b.Constant(DoubleT, 2d), isChecked: true)))), "Add of double has no checked form");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Binary(BinaryOp.Equal, b.Constant(new PrimitiveType(Primitive.Decimal), 1m), b.Constant(new PrimitiveType(Primitive.Decimal), 1m))))),
            "an operator works on primitives only");
        // Two narrow operands of different types promote to one int.
        Assert.Empty(Findings(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("z", Int), b.Binary(BinaryOp.Add, b.Constant(ByteT, (byte)1), b.Constant(new PrimitiveType(Primitive.Int16), (short)2)))))));
    }

    /// <summary>R2-1: <c>==</c> and <c>!=</c> of a non-primitive are an identity comparison only on a class C# compares by reference and the CLI by <c>ceq</c> on
    /// <c>O</c>: object, an array, a module interface, a module class with no equality operator. A struct, a record struct, a record class, a delegate, a class that
    /// declares <c>op_Equality</c>, a generic parameter, a runtime type and a string are each a finding (their equality is a call). R3-1: so is a class whose base
    /// class is one of those (a base's operator applies to its derived classes, ECMA-334 clause 12.4.6) or a runtime type; a class deriving from a plain class or
    /// from object compares by identity.</summary>
    [Theory]
    [InlineData("struct", false)]
    [InlineData("record struct", false)]
    [InlineData("record class", false)]
    [InlineData("delegate", false)]
    [InlineData("class with op_Equality", false)]
    [InlineData("generic parameter", false)]
    [InlineData("runtime type", false)]
    [InlineData("string", false)]
    [InlineData("by-ref", false)]
    [InlineData("class", true)]
    [InlineData("interface", true)]
    [InlineData("array", true)]
    [InlineData("object", true)]
    [InlineData("derived from class with op_Equality", false)]
    [InlineData("derived from record class", false)]
    [InlineData("derived from runtime type", false)]
    [InlineData("derived from class", true)]
    [InlineData("derived from object", true)]
    public void AnEqualityOfNonPrimitives_IsIdentityOnlyOnAReferenceClass(string shape, bool identity)
    {
        EmitType operand = shape switch
        {
            "generic parameter" => new GenericParameter(0, GenericOwner.Type),
            "runtime type" => ExceptionT,
            "string" => Str,
            "by-ref" => new ByRefType(Int, EmitRefKind.Ref),
            "array" => new ArrayType(Int),
            "object" => Obj,
            _ => new ModuleType("Prog.T"),
        };
        var module = Wrap(b =>
        {
            var (x, y) = (b.NewLocal("x", operand), b.NewLocal("y", operand));
            return b.Block(b.LocalDecl(x, b.Default(operand)), b.LocalDecl(y, b.Default(operand)),
                b.Do(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(x)), b.Load(b.LocalAt(y)))), b.Do(b.Binary(BinaryOp.NotEqual, b.Load(b.LocalAt(x)), b.Load(b.LocalAt(y)))));
        }, extraTypes: b =>
        {
            TypeDecl Declare(string name, string kind, EmitType? baseType)
            {
                var (declKind, synthesis) = kind switch
                {
                    "struct" => (TypeDeclKind.Struct, Synthesis.None),
                    "record struct" => (TypeDeclKind.Struct, Synthesis.RecordMembers),
                    "record class" => (TypeDeclKind.Class, Synthesis.RecordMembers),
                    "delegate" => (TypeDeclKind.Delegate, Synthesis.None),
                    "interface" => (TypeDeclKind.Interface, Synthesis.None),
                    _ => (TypeDeclKind.Class, Synthesis.None),
                };
                var self = new ModuleType("Prog." + name);
                ImmutableArray<MethodDecl> methods = kind == "class with op_Equality"
                    ? [b.Stamp(new MethodDecl("op_Equality", [b.Stamp(new ParameterDecl("a", self, Nullability.Oblivious, EmitRefKind.None, null)),
                        b.Stamp(new ParameterDecl("c", self, Nullability.Oblivious, EmitRefKind.None, null))], Bool, Nullability.Oblivious, MethodModifiers.Static,
                        Visibility.Public, [], null, b.Block(b.Return(b.Constant(Bool, true))), []))]
                    : [];
                return b.Stamp(new TypeDecl(name, declKind, Visibility.Public, TypeModifiers.None, baseType, [], [], [], methods, [], [], [], [], synthesis));
            }
            if (!shape.StartsWith("derived from ", StringComparison.Ordinal)) return [Declare("T", shape, null)];
            string baseShape = shape["derived from ".Length..];
            return baseShape switch
            {
                "object" => [Declare("T", "class", Obj)],
                "runtime type" => [Declare("T", "class", ExceptionT)],
                _ => [Declare("B", baseShape, null), Declare("T", "class", new ModuleType("Prog.B"))],
            };
        });
        var findings = Findings(module).Where(f => f.Message.Contains("compared for identity", StringComparison.Ordinal)).ToList();
        if (identity) Assert.Empty(findings);
        else Assert.Equal(2, findings.Count);       // the == and the !=
    }

    /// <summary>R3-1 sibling: an inherited field or method is reached through an instance of a derived module class (C# and IL alike, no conversion); an
    /// instance of an unrelated class is still a finding.</summary>
    [Fact]
    public void AnInheritedMember_IsReachedThroughADerivedInstance()
    {
        var (baseT, derived, other) = (new ModuleType("Prog.B"), new ModuleType("Prog.D"), new ModuleType("Prog.O"));
        var field = new FieldRef(baseT, "count", Int, false);
        var method = new MethodRef(baseT, "Touch", [], VoidT, false, 0);
        EmitModule Through(EmitType instanceType) => Wrap(b =>
        {
            var x = b.NewLocal("x", instanceType);
            return b.Block(b.LocalDecl(x, b.Default(instanceType)), b.Do(b.Load(b.FieldAt(b.Load(b.LocalAt(x)), field))), b.Do(b.Call(method, b.Load(b.LocalAt(x)))));
        }, extraTypes: b =>
        [
            b.Stamp(new TypeDecl("B", TypeDeclKind.Class, Visibility.Public, TypeModifiers.None, null, [], [], [], [], [], [], [], [], Synthesis.None)),
            b.Stamp(new TypeDecl("D", TypeDeclKind.Class, Visibility.Public, TypeModifiers.None, baseT, [], [], [], [], [], [], [], [], Synthesis.None)),
            b.Stamp(new TypeDecl("O", TypeDeclKind.Class, Visibility.Public, TypeModifiers.None, null, [], [], [], [], [], [], [], [], Synthesis.None)),
            b.Stamp(new TypeDecl("S", TypeDeclKind.Struct, Visibility.Public, TypeModifiers.None, baseT, [], [], [], [], [], [], [], [], Synthesis.None)),
        ]);
        Assert.Empty(Findings(Through(derived)).Where(f => !f.Message.StartsWith("D2:", StringComparison.Ordinal)));
        AssertFinding(Through(other), "the instance of field 'count' is this:Prog.O, expected this:Prog.B or a class deriving from it");
        AssertFinding(Through(other), "the receiver of 'Touch' is this:Prog.O");
        // R4-1: a struct that declares a class base is rule D2, and a value of it reaches no member of that base.
        var throughStruct = Through(new ModuleType("Prog.S"));
        AssertFinding(throughStruct, "D2: a struct declares a base type");
        AssertFinding(throughStruct, "the instance of field 'count' is this:Prog.S");
        AssertFinding(throughStruct, "the receiver of 'Touch' is this:Prog.S");
    }

    /// <summary>R1-2: a local ends with the block that declares it; a catch variable with its clause.</summary>
    [Fact]
    public void ALocal_IsUsedOnlyInsideTheBlockThatDeclaresIt()
    {
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.Block(b.LocalDecl(v, b.Constant(Int, 1))), b.Do(b.Load(b.LocalAt(v))));
        }), "local 'v' is used outside the scope that declares it");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.If(b.Constant(Bool, true), b.Block(b.LocalDecl(v, b.Constant(Int, 1)))), b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 2))));
        }), "local 'v' is used outside the scope that declares it");
        AssertFinding(Wrap(b =>
        {
            var e = b.NewLocal("e", ExceptionT);
            return b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, e, null, b.Block())]), b.Do(b.Load(b.LocalAt(e))));
        }), "local 'e' is used outside the scope that declares it");
        // Inside its block, and in a block nested in it, the local is in scope.
        Assert.Empty(Findings(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.Block(b.LocalDecl(v, b.Constant(Int, 1)), b.Block(b.Do(b.Load(b.LocalAt(v))))));
        })));
    }

    /// <summary>R1-3: the checker never throws, though the tree's own types cannot be computed: an element of a non-array and a dereference of a non-by-ref under an
    /// operator, a call, a clone and a conditional.</summary>
    [Fact]
    public void TheChecker_NeverThrows_OnATreeWhoseTypesCannotBeComputed()
    {
        static EmitExpr BadElement(EmitBuilder b) => b.Load(b.ElementAt(b.Constant(Int, 1), b.Constant(Int, 0)));
        static EmitExpr BadDeref(EmitBuilder b) => b.Load(b.DerefAt(b.Constant(Int, 1)));
        var record = new PropertyRef(Self, "A", Int, null, new MethodRef(Self, "set_A", [Int], VoidT, false, 0), true);
        var module = Wrap(b => b.Block(
            b.Do(b.Binary(BinaryOp.Add, BadElement(b), b.Constant(Int, 1))),
            b.Do(b.Unary(UnaryOp.Negate, BadDeref(b))),
            b.Do(b.Call(WriteLine, null, b.Binary(BinaryOp.Multiply, BadDeref(b), BadElement(b)))),
            b.Do(b.CloneWith(BadElement(b), b.PropertyInit(record, b.Constant(Int, 1)))),
            b.Do(b.Conditional(b.Constant(Bool, true), BadElement(b), BadDeref(b))),
            b.Do(b.Store(b.ElementAt(BadElement(b), b.Constant(Int, 0)), b.Constant(Int, 1)))));
        Assert.Throws<InvalidOperationException>(() => ((ExprStmt)module.Declaration.Types[0].Methods[0].Body!.Statements[0]).Expr.Type);
        var findings = Findings(module);       // returns, and reports
        Assert.Contains(findings, f => f.Message.Contains("an element of a value that is no array", StringComparison.Ordinal));
        Assert.Contains(findings, f => f.Message.Contains("a dereference of a value that is no by-ref", StringComparison.Ordinal));
        Assert.Throws<EmitTreeCheckException>(() => EmitTreeChecker.CheckOrThrow(module));
    }

    /// <summary>R1-5: a constant holds a value of exactly its type, in a body and in a declaration.</summary>
    [Fact]
    public void AConstant_HoldsAValueOfItsType_OrNullForAReference()
    {
        var enumT = new RuntimeType(new TypeRef("System.Runtime", "System", "DayOfWeek", 0));
        AssertFinding(Wrap(b => b.Block(b.Do(b.Constant(Self, "new Rec { A = 1 }")))), "a constant of type this:Prog holds a String");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Constant(Obj, "boxed")))), "a constant of type object holds a String");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Constant(Int, null)))), "a null constant of int, a value type");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Constant(new ArrayType(Int), new[] { 1 })))), "a constant of type int[] holds a Int32[]");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Constant(enumT, "Monday")))), "holds a String");
        Assert.Empty(Findings(Wrap(b => b.Block(b.Do(b.Constant(enumT, 1)), b.Do(b.Constant(Str, null)), b.Do(b.Constant(Obj, null)), b.Do(b.Constant(Self, null))))));
        // A declaration's constants obey the same rule: a field's value, a parameter's default.
        var b0 = new EmitBuilder();
        using var scope = b0.Family(EmitFamily.ProgramShell);
        var field = b0.Stamp(new FieldDecl("F", Int, Nullability.Oblivious, true, true, Visibility.Public, b0.Constant(Int, "seven"), []));
        var parameter = b0.Stamp(new ParameterDecl("p", Int, Nullability.Oblivious, EmitRefKind.None, b0.Constant(Int, null)));
        var method = b0.Stamp(new MethodDecl("M", [parameter], VoidT, Nullability.Oblivious, MethodModifiers.Static, Visibility.Public, [], null, b0.Block(), []));
        var type = b0.Stamp(new TypeDecl("C", TypeDeclKind.Class, Visibility.Public, TypeModifiers.None, null, [], [], [field], [method], [], [], [], [], Synthesis.None));
        var module = new EmitModule([], b0.Stamp(new ModuleDecl("M", [type], [])));
        AssertFinding(module, "a constant of type int holds a String");
        AssertFinding(module, "a null constant of int, a value type");
    }

    /// <summary>R1-6: no two methods of a type share a signature; an overload by parameter type is fine, one by ref kind alone is not (C# overloads on neither ref, in nor out).</summary>
    [Fact]
    public void TwoMethodsOfOneSignature_AreRefused_AndAnOverloadIsNot()
    {
        static EmitModule Methods(params (string Name, EmitType Parameter, EmitRefKind Kind)[] methods)
        {
            var b = new EmitBuilder();
            using var scope = b.Family(EmitFamily.ProgramShell);
            var declared = methods.Select(m => b.Stamp(new MethodDecl(m.Name, [b.Stamp(new ParameterDecl("p", m.Kind == EmitRefKind.None ? m.Parameter : new ByRefType(m.Parameter, m.Kind),
                Nullability.Oblivious, m.Kind, null))], VoidT, Nullability.Oblivious, MethodModifiers.Static, Visibility.Public, [], null, b.Block(), []))).ToImmutableArray();
            var type = b.Stamp(new TypeDecl("C", TypeDeclKind.Class, Visibility.Public, TypeModifiers.None, null, [], [], [], declared, [], [], [], [], Synthesis.None));
            return new EmitModule([], b.Stamp(new ModuleDecl("M", [type], [])));
        }
        Assert.Empty(Findings(Methods(("M", Int, EmitRefKind.None), ("M", Long, EmitRefKind.None), ("N", Int, EmitRefKind.None))));
        AssertFinding(Methods(("M", Int, EmitRefKind.None), ("M", Int, EmitRefKind.None)), "two methods of the type have the signature M`0(int)");
        AssertFinding(Methods(("M", Int, EmitRefKind.Ref), ("M", Int, EmitRefKind.Out)), "two methods of the type have the signature M`0(byref int)");
    }

    /// <summary>R1-6: the test hosts check every lowered tree in throwing mode (the plan's D7): this host carries the switch, under the spelling the shared audit asserts.</summary>
    [Fact]
    public void ThisTestHost_ChecksEveryLoweredTree()
    {
        Assert.Equal(WiseOwl.Cobol.Tests.Shared.Gate.GateLegAudit.CheckEmitTreeSwitch, EmitTreeChecker.TestHostSwitch);
        Assert.True(EmitTreeChecker.CheckedOnEveryLowering);
    }

    // ── the hatch ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void TheMigrationHatch_IsPassedThroughUnchecked()
    {
        var w = new WiseOwl.Cobol.Lowering.CodeWriter();
        w.StartUnit("program X");
        w.Line("int a = 1;");
        var module = w.ToModule("M");
        Assert.Empty(Findings(module));
        var unit = Assert.Single(module.Units);
        var statements = Assert.IsType<UnconvertedStatements>(unit.Body);
        Assert.Equal(EmitFamily.Unconverted, statements.Origin);
        Assert.Equal("EmitTreeCheckerTests.cs#TheMigrationHatch_IsPassedThroughUnchecked", statements.Site);   // a path outside src/ names its file alone
    }
}
