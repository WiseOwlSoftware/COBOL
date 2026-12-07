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
        var module = Wrap(b => b.Block(), extraTypes: b => [b.Stamp(new TypeDecl("Prog", TypeDeclKind.Class, Visibility.Public, null, [], [], [], [], [], [], [], [], Synthesis.None))]);
        // A nested type named Prog is Prog.Prog and is no clash; the duplicate is two top-level types.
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
    [InlineData(ConversionKind.NumericWiden, null)]
    [InlineData(ConversionKind.Box, "a box of long")]
    public void AConversion_HasTheOperandsItsKindStates(ConversionKind kind, string? expected)
    {
        // long -> int is identity only when the types are equal; box wants a value type; widen wants numeric primitives.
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
        AssertFinding(Wrap(b => b.Block(b.Do(b.Unary(UnaryOp.Not, b.Constant(Int, 1))))), "an operator works on primitives only");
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
        var type = b.Stamp(new TypeDecl("C", TypeDeclKind.Class, Visibility.Public, null, [], [], [], [bodiless, abstractWithBody], [], [], [], [], Synthesis.None));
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
