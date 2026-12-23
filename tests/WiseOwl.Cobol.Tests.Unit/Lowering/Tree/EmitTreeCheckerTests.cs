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

    /// <summary>An object type the module does not declare (<see cref="EmitModule.OoTypes"/>: an object class written as text or imported)
    /// resolves, and is a reference a null test may test (B9); the same tree without it is refused on both counts.</summary>
    [Fact]
    public void AnObjectTypeTheModuleDoesNotDeclare_Resolves_AndIsAReference()
    {
        var module = Wrap(b =>
        {
            var m = b.NewLocal("m", new ModuleType("Account"));
            return b.Block(b.LocalDecl(m, b.Constant(new ModuleType("Account"), null)), b.Do(b.Call(WriteLine, null, b.Conditional(b.IsNull(b.Load(b.LocalAt(m))), b.Constant(Str, "y"), b.Constant(Str, "n")))));
        });
        var refused = Findings(module);
        Assert.Contains(refused, f => f.Message.Contains("declares no type 'Account'", StringComparison.Ordinal));
        Assert.Contains(refused, f => f.Message.Contains("B9:", StringComparison.Ordinal));
        Assert.Empty(Findings(module with { OoTypes = [new OoType("Account", new TypeRef("LIB", "Cobol.LIB", "Account", 0))] }));
    }

    /// <summary>B5 (kb/Work PB6977): an instance method group binds by <c>ldftn</c>, so its method may not be one an object class the module writes as text declares
    /// (<see cref="EmitModule.OoTypes"/>), which may be virtual and need <c>ldvirtftn</c>.</summary>
    [Fact]
    public void AnInstanceMethodGroupOfAnObjectType_IsRefused()
    {
        var account = new ModuleType("Account");
        var action = new RuntimeType(new TypeRef("System.Runtime", "System", "Action", 0));
        var module = Wrap(b =>
        {
            var m = b.NewLocal("m", account);
            return b.Block(b.LocalDecl(m, b.Constant(account, null)), Use(b, b.MethodGroup(new MethodRef(account, "Close", [], VoidT, false, 0), action, b.Load(b.LocalAt(m)))));
        });
        Assert.Contains(Findings(module with { OoTypes = [new OoType("Account", new TypeRef("LIB", "Cobol.LIB", "Account", 0))] }), f => f.Message.Contains("B5: the method group Close is an instance method of the object type", StringComparison.Ordinal));
    }

    [Fact]
    public void TwoTypesOfOneName_AreRefused()
    {
        var module = Wrap(b => b.Block(), extraTypes: b => [TypeOf(b, "Other")]);
        // A nested type is qualified by its outer one, Prog.Other, and is no clash; the duplicate is two top-level types. (A nested type named as its outer
        // type is rule D6, EmitDeclarationRulesTests.)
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
    [InlineData(ConversionKind.TryReference, "an 'as' conversion from long to int: both are references")]
    public void AConversion_HasTheOperandsItsKindStates(ConversionKind kind, string? expected)
    {
        // long -> int is identity only when the types are equal, a narrowing and never a widening; box wants a value type.
        var module = Wrap(b => b.Block(Use(b, b.Convert(b.Constant(Long, 1L), Int, kind))));
        if (expected is null) { Assert.Empty(Findings(module)); return; }
        if (kind == ConversionKind.Box)
        {
            module = Wrap(b => b.Block(b.Do(b.Convert(b.Constant(Str, "s"), Obj, kind))));
            expected = "a box of string, which is a reference";
        }
        AssertFinding(module, expected);
    }

    [Fact]
    public void AnAsConversion_IsBetweenReferences_AndNeverImplicit()
    {
        Assert.Empty(Findings(Wrap(b => b.Block(Use(b, b.Convert(b.Constant(Obj, null), Str, ConversionKind.TryReference))))));
        AssertFinding(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("s", Str), b.Convert(b.Constant(Obj, null), Str, ConversionKind.TryReference, isImplicit: true)))),
            "a TryReference conversion cannot be implicit");
    }

    [Fact]
    public void AUserDefinedConversion_NamesAnOperatorOfTheRightSignature()
    {
        var widen = new MethodRef(new PrimitiveType(Primitive.Int128), "op_Implicit", [Long], new PrimitiveType(Primitive.Int128), true, 0);
        var wide = new PrimitiveType(Primitive.Int128);
        Assert.Empty(Findings(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("w", wide), b.Convert(b.Constant(Long, 1L), wide, ConversionKind.UserDefined, isImplicit: true, userMethod: widen))))));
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
        AssertFinding(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.Add, b.Constant(Int, 1), b.Constant(Long, 1L))))), "the operands are one type");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.Add, b.Constant(new PrimitiveType(Primitive.Int128), (Int128)1), b.Constant(new PrimitiveType(Primitive.Int128), (Int128)2))))),
            "an operator works on primitives only");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.ShiftLeft, b.Constant(Int, 1), b.Constant(Long, 1L))))), "needs an integral left operand and an int count");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.Divide, b.Constant(Int, 1), b.Constant(Int, 1), isChecked: true)))), "has no checked form");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Unary(UnaryOp.Not, b.Constant(Int, 1))))), "no operator of the tree takes it");
        AssertFinding(Wrap(b => b.Block(b.If(b.Constant(Int, 1), b.Block()))), "an if's condition is int, expected bool");
        AssertFinding(Wrap(b => b.Block(b.Do(b.Logical(LogicalOp.AndAlso, b.Constant(Bool, true), b.Constant(Int, 1))))), "operand 2 of AndAlso is int, expected bool");
        Assert.Empty(Findings(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.Equal, b.Constant(Int, 1), b.Constant(Int, 1)))))));
    }

    [Fact]
    public void ConstantsHoldTheirTypesValue()
        => AssertFinding(Wrap(b => b.Block(Use(b, b.Constant(Int, "one")))), "a constant of type int holds a String");

    // ── places ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void Places_AreUsedAsTheirKindsState()
    {
        var instanceField = new FieldRef(Self, "count", Int, false);
        var staticField = new FieldRef(Self, "total", Int, true);
        Func<EmitBuilder, ImmutableArray<FieldDecl>> fields = b => [FieldOf(b, "count", Int), FieldOf(b, "total", Int, isStatic: true)];
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.FieldAt(null, instanceField)))), isStatic: false, fields: fields), "instance field 'count' has no instance");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), staticField)))), fields: fields), "static field 'total' is accessed through an instance");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.ThisAt(Self)))), isStatic: true), "this is used where there is no instance");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.ParamAt(3, "p", Int))))), "parameter 3 does not exist");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.ParamAt(0, "q", Int)))), parameters: [new ParameterDecl("p", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
            "parameter 0 is named 'p', not 'q'");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.ElementAt(b.Constant(Int, 1), b.Constant(Int, 0)))))), "an element of a value that is no array");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.DerefAt(b.Constant(Int, 1)))))), "a dereference of a value that is no by-ref");
        Assert.Empty(Findings(Wrap(b => b.Block(Use(b, b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), instanceField)))), isStatic: false, fields: fields)));
        Assert.Empty(Findings(Wrap(b => b.Block(Use(b, b.Load(b.ParamAt(0, "p", Int)))), parameters: [new ParameterDecl("p", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }])));
    }

    // ── locals and definite assignment ───────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void ALocal_IsReadOnlyAfterItIsDefinitelyAssigned()
    {
        AssertFinding(Wrap(b => { var v = b.NewLocal("v", Int); return b.Block(b.LocalDecl(v), Use(b, b.Load(b.LocalAt(v)))); }), "'v' is read before it is definitely assigned");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), b.If(b.Constant(Bool, true), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))))), Use(b, b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), b.While(b.Constant(Bool, true), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))))), Use(b, b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), b.Do(b.Logical(LogicalOp.AndAlso, b.Constant(Bool, false), b.Binary(BinaryOp.Equal, b.Store(b.LocalAt(v), b.Constant(Int, 1)), b.Constant(Int, 1)))),
                Use(b, b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
        Assert.Empty(Findings(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v),
                b.If(b.Constant(Bool, true), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1)))), b.Block(b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 2))))),
                Use(b, b.Load(b.LocalAt(v))));
        })));
    }

    /// <summary>C#'s "definitely assigned when true" (ECMA-334 §9.4.4): what a later operand of an AND assigns is assigned where the AND is true, in the statement it guards and in the
    /// operands after it, and nowhere else; an OR guarantees only its first operand.</summary>
    [Fact]
    public void ALocalALaterOperandAssigns_IsAssignedWhereTheAndIsTrue_AndNowhereElse()
    {
        static EmitExpr Assigns(EmitBuilder b, Local v) => b.Binary(BinaryOp.Equal, b.Store(b.LocalAt(v), b.Constant(Int, 1)), b.Constant(Int, 1));
        static EmitExpr Reads(EmitBuilder b, Local v) => b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(v)), b.Constant(Int, 1));
        EmitExpr And(EmitBuilder b, Local v) => b.Logical(LogicalOp.AndAlso, b.Constant(Bool, true), Assigns(b, v));
        ImmutableArray<EmitTreeFinding> Of(Func<EmitBuilder, Local, EmitStmt> body) => Findings(Wrap(b => { var v = b.NewLocal("v", Int); return b.Block(b.LocalDecl(v), body(b, v)); }));
        const string unassigned = "'v' is read before it is definitely assigned";

        Assert.Empty(Of((b, v) => b.If(And(b, v), b.Block(Use(b, b.Load(b.LocalAt(v)))))));
        Assert.Empty(Of((b, v) => b.While(And(b, v), b.Block(Use(b, b.Load(b.LocalAt(v)))))));
        Assert.Empty(Of((b, v) => b.If(b.Logical(LogicalOp.AndAlso, And(b, v), Reads(b, v)), b.Block())));
        Assert.Empty(Of((b, v) => b.If(b.Logical(LogicalOp.AndAlso, b.Constant(Bool, true), And(b, v), Reads(b, v)), b.Block(Use(b, b.Load(b.LocalAt(v)))))));
        Assert.Contains(Of((b, v) => b.If(And(b, v), b.Block(), b.Block(Use(b, b.Load(b.LocalAt(v)))))), f => f.Message.Contains(unassigned, StringComparison.Ordinal));
        Assert.Contains(Of((b, v) => b.Block(b.If(And(b, v), b.Block()), Use(b, b.Load(b.LocalAt(v))))), f => f.Message.Contains(unassigned, StringComparison.Ordinal));
        Assert.Contains(Of((b, v) => b.If(b.Logical(LogicalOp.OrElse, b.Constant(Bool, true), Assigns(b, v)), b.Block(Use(b, b.Load(b.LocalAt(v)))))),
            f => f.Message.Contains(unassigned, StringComparison.Ordinal));
        Assert.Contains(Of((b, v) => b.If(b.Logical(LogicalOp.OrElse, And(b, v), Reads(b, v)), b.Block())), f => f.Message.Contains(unassigned, StringComparison.Ordinal));
    }

    [Fact]
    public void ALocalAssignedBeforeAForwardGoto_IsAssignedAtTheLabel_AndOneAssignedAfterIsNot()
    {
        Assert.Empty(Findings(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            var done = b.NewLabel("done");
            return b.Block(b.LocalDecl(v), b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))), b.If(b.Constant(Bool, true), b.Block(b.Goto(done))), b.Label(done), Use(b, b.Load(b.LocalAt(v))));
        })));
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            var done = b.NewLabel("done");
            return b.Block(b.LocalDecl(v), b.If(b.Constant(Bool, true), b.Block(b.Goto(done))), b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 1))), b.Label(done), Use(b, b.Load(b.LocalAt(v))));
        }), "'v' is read before it is definitely assigned");
    }

    [Fact]
    public void ALocalUsedOutsideItsDeclaration_OrDeclaredTwice_IsRefused()
    {
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.LocalAt(b.NewLocal("ghost", Int)))))), "'ghost' is used outside the scope that declares it");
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
            var l = b.NewLabel("exit");
            return b.Block(b.Try(b.Block(), [], b.Block(b.Goto(l))), b.Label(l));
        }), "goto 'exit' leaves a finally block");
        AssertFinding(Wrap(b => b.Block(b.Try(b.Block(), [], b.Block(b.Return())))), "a return leaves a finally block");
        // A goto out of the try body to an enclosing label is the one leaving jump the IL emitter emits as leave.
        Assert.Empty(Findings(Wrap(b => { var l = b.NewLabel("exit"); return b.Block(b.Try(b.Block(b.Goto(l)), [], b.Block()), b.Label(l)); })));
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

    // ── closures ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void ACapturedVariable_IsReachedOnlyThroughItsEnvironment()
    {
        AssertFinding(Wrap(b => b.Block(Use(b, b.Load(b.Captured(b.NewEnvironment(), b.NewLocal("c", Int)))))), "closure environment 0 is not in scope");
        AssertFinding(Wrap(b =>
        {
            int env = b.NewEnvironment();
            var held = b.NewLocal("held", Int);
            return b.Block(b.DisplayClass(env, [held], false, b.Block(Use(b, b.Load(b.Captured(env, b.NewLocal("other", Int)))))));
        }), "does not hold variable 'other'");
        // A local another builder made has the held variable's id by chance: it is not that variable.
        AssertFinding(Wrap(b =>
        {
            int env = b.NewEnvironment();
            var held = b.NewLocal("held", Int);
            return b.Block(b.DisplayClass(env, [held], false, b.Block(Use(b, b.Load(b.Captured(env, new Local(held.Id, "stray", Int)))))));
        }), "does not hold variable 'stray'");
        // The environment ends with its scope.
        AssertFinding(Wrap(b =>
        {
            int env = b.NewEnvironment();
            var held = b.NewLocal("held", Int);
            return b.Block(b.DisplayClass(env, [held], false, b.Block()), Use(b, b.Load(b.Captured(env, held))));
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

    /// <summary><c>byte + byte</c> is an <c>int</c> (both C# and the CLI promote), so storing it into a <c>byte</c> without a narrowing conversion is a finding, and the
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

    /// <summary>The pairs on which C# and the CLI disagree are refused, so the lowering states the widening: <c>-uint</c> (C# long, CLI int32), <c>byte + uint</c>
    /// (C# converts the byte to uint), and a checked float operation (no <c>add.ovf</c> of a float).</summary>
    [Fact]
    public void TheOperatorsCSharpAndTheCliDisagreeOn_AreRefused()
    {
        AssertFinding(Wrap(b => b.Block(Use(b, b.Unary(UnaryOp.Negate, b.Constant(UIntT, 1u))))), "Negate of uint: no operator of the tree takes it");
        Assert.Empty(Findings(Wrap(b => b.Block(Use(b, b.Unary(UnaryOp.Negate, b.Convert(b.Constant(UIntT, 1u), Long, ConversionKind.NumericWiden)))))));   // an operand's widening is explicit (B2)
        AssertFinding(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.Add, b.Constant(ByteT, (byte)1), b.Constant(UIntT, 1u))))), "the operands are one type after promotion");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.Add, b.Constant(DoubleT, 1d), b.Constant(DoubleT, 2d), isChecked: true)))), "Add of double has no checked form");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Binary(BinaryOp.Equal, b.Constant(new PrimitiveType(Primitive.Decimal), 1m), b.Constant(new PrimitiveType(Primitive.Decimal), 1m))))),
            "an operator works on primitives only");
        // Two narrow operands of different types promote to one int.
        Assert.Empty(Findings(Wrap(b => b.Block(b.LocalDecl(b.NewLocal("z", Int), b.Binary(BinaryOp.Add, b.Constant(ByteT, (byte)1), b.Constant(new PrimitiveType(Primitive.Int16), (short)2)))))));
    }

    /// <summary><c>==</c> and <c>!=</c> of a non-primitive are an identity comparison only on a class C# compares by reference and the CLI by <c>ceq</c> on
    /// <c>O</c>: object, an array, a module sealed class with no equality operator (it has no base class, so no base operator applies). A record struct, a class
    /// that declares <c>op_Equality</c>, a generic parameter, a by-ref, a runtime type and a string are each a finding (their equality is a call).</summary>
    [Theory]
    [InlineData("record struct", false)]
    [InlineData("class with op_Equality", false)]
    [InlineData("generic parameter", false)]
    [InlineData("runtime type", false)]
    [InlineData("string", false)]
    [InlineData("by-ref", false)]
    [InlineData("class", true)]
    [InlineData("array", true)]
    [InlineData("object", true)]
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
                Use(b, b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(x)), b.Load(b.LocalAt(y)))), Use(b, b.Binary(BinaryOp.NotEqual, b.Load(b.LocalAt(x)), b.Load(b.LocalAt(y)))));
        }, extraTypes: b =>
        {
            var self = new ModuleType("Prog.T");
            ImmutableArray<MethodDecl> methods = shape == "class with op_Equality"
                ? [MethodOf(b, "op_Equality", Bool, isStatic: true, parameters: [ParamOf(b, "a", self), ParamOf(b, "c", self)], body: b.Block(b.Return(b.Constant(Bool, true))))]
                : [];
            return [TypeOf(b, "T", shape == "record struct" ? TypeDeclKind.RecordStruct : TypeDeclKind.SealedClass, methods: methods)];
        });
        var findings = Findings(module).Where(f => f.Message.Contains("compared for identity", StringComparison.Ordinal)).ToList();
        if (identity) Assert.Empty(findings);
        else Assert.Equal(2, findings.Count);       // the == and the !=
    }

    /// <summary>A member is reached through an instance of its declaring type: the module declares no base class, so an instance of another class is a finding.</summary>
    [Fact]
    public void AMember_IsReachedThroughAnInstanceOfItsDeclaringType()
    {
        var (declaring, other) = (new ModuleType("Prog.B"), new ModuleType("Prog.O"));
        var field = new FieldRef(declaring, "count", Int, false);
        var method = new MethodRef(declaring, "Touch", [], VoidT, false, 0);
        EmitModule Through(EmitType instanceType) => Wrap(b =>
        {
            var x = b.NewLocal("x", instanceType);
            return b.Block(b.LocalDecl(x, b.Default(instanceType)), Use(b, b.Load(b.FieldAt(b.Load(b.LocalAt(x)), field))), b.Do(b.Call(method, b.Load(b.LocalAt(x)))));
        }, extraTypes: b => [TypeOf(b, "B", fields: [FieldOf(b, "count", Int)], methods: [MethodOf(b, "Touch")]), TypeOf(b, "O")]);
        Assert.Empty(Findings(Through(declaring)));
        AssertFinding(Through(other), "the instance of field 'count' is this:Prog.O, expected this:Prog.B");
        AssertFinding(Through(other), "the receiver of 'Touch' is this:Prog.O");
    }

    /// <summary>⛔ B23: an object's method takes the object reference (ECMA-335 III.4.2): a receiver that is the address of a class instance is a finding, the address of a struct is
    /// its by-address receiver, and the class instance itself is the receiver C# passes.</summary>
    [Fact]
    public void AnObjectsMethod_TakesTheObjectReference_NotItsAddress()
    {
        var (klass, record) = (new ModuleType("Prog.B"), new ModuleType("Prog.S"));
        EmitModule Through(EmitType type, bool byAddress) => Wrap(b =>
        {
            var x = b.NewLocal("x", type);
            var method = new MethodRef(type, "Touch", [], VoidT, false, 0);
            return b.Block(b.LocalDecl(x, b.Default(type)), b.Do(b.Call(method, byAddress ? b.AddressOf(b.LocalAt(x), EmitRefKind.In) : b.Load(b.LocalAt(x)))));
        }, extraTypes: b => [TypeOf(b, "B", methods: [MethodOf(b, "Touch")]), TypeOf(b, "S", TypeDeclKind.RecordStruct, methods: [MethodOf(b, "Touch")])]);
        Assert.Empty(Findings(Through(klass, byAddress: false)).Where(f => f.Message.Contains("the receiver of", StringComparison.Ordinal)));
        Assert.Empty(Findings(Through(record, byAddress: true)).Where(f => f.Message.Contains("the receiver of", StringComparison.Ordinal)));
        AssertFinding(Through(klass, byAddress: true), "B23: the receiver of 'Touch' is the address of a this:Prog.B, a reference type");
    }

    /// <summary>A local ends with the block that declares it; a catch variable with its clause.</summary>
    [Fact]
    public void ALocal_IsUsedOnlyInsideTheBlockThatDeclaresIt()
    {
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.Block(b.LocalDecl(v, b.Constant(Int, 1))), Use(b, b.Load(b.LocalAt(v))));
        }), "local 'v' is used outside the scope that declares it");
        AssertFinding(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.If(b.Constant(Bool, true), b.Block(b.LocalDecl(v, b.Constant(Int, 1)))), b.Do(b.Store(b.LocalAt(v), b.Constant(Int, 2))));
        }), "local 'v' is used outside the scope that declares it");
        AssertFinding(Wrap(b =>
        {
            var e = b.NewLocal("e", ExceptionT);
            return b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, e, null, b.Block())]), Use(b, b.Load(b.LocalAt(e))));
        }), "local 'e' is used outside the scope that declares it");
        // Inside its block, and in a block nested in it, the local is in scope.
        Assert.Empty(Findings(Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.Block(b.LocalDecl(v, b.Constant(Int, 1)), b.Block(Use(b, b.Load(b.LocalAt(v))))));
        })));
    }

    /// <summary>The checker never throws, though the tree's own types cannot be computed: an element of a non-array and a dereference of a non-by-ref under an
    /// operator, a call, a clone and a conditional.</summary>
    [Fact]
    public void TheChecker_NeverThrows_OnATreeWhoseTypesCannotBeComputed()
    {
        static EmitExpr BadElement(EmitBuilder b) => b.Load(b.ElementAt(b.Constant(Int, 1), b.Constant(Int, 0)));
        static EmitExpr BadDeref(EmitBuilder b) => b.Load(b.DerefAt(b.Constant(Int, 1)));
        var record = new PropertyRef(Self, "A", Int, null, new MethodRef(Self, "set_A", [Int], VoidT, false, 0), true);
        var module = Wrap(b => b.Block(
            Use(b, b.Binary(BinaryOp.Add, BadElement(b), b.Constant(Int, 1))),
            Use(b, b.Unary(UnaryOp.Negate, BadDeref(b))),
            b.Do(b.Call(WriteLine, null, b.Binary(BinaryOp.Multiply, BadDeref(b), BadElement(b)))),
            b.Do(b.CloneWith(BadElement(b), b.PropertyInit(record, b.Constant(Int, 1)))),
            Use(b, b.Conditional(b.Constant(Bool, true), BadElement(b), BadDeref(b))),
            b.Do(b.Store(b.ElementAt(BadElement(b), b.Constant(Int, 0)), b.Constant(Int, 1)))));
        Assert.Throws<InvalidOperationException>(() => ((LocalDecl)module.Declaration.Types[0].Methods[0].Body!.Statements[0]).Init!.Type);
        var findings = Findings(module);       // returns, and reports
        Assert.Contains(findings, f => f.Message.Contains("an element of a value that is no array", StringComparison.Ordinal));
        Assert.Contains(findings, f => f.Message.Contains("a dereference of a value that is no by-ref", StringComparison.Ordinal));
        Assert.Throws<EmitTreeCheckException>(() => EmitTreeChecker.CheckOrThrow(module));
    }

    /// <summary>A constant holds a value of exactly its type, in a body and in a declaration.</summary>
    [Fact]
    public void AConstant_HoldsAValueOfItsType_OrNullForAReference()
    {
        var enumT = new RuntimeType(new TypeRef("System.Runtime", "System", "DayOfWeek", 0));
        AssertFinding(Wrap(b => b.Block(Use(b, b.Constant(Self, "new Rec { A = 1 }")))), "a constant of type this:Prog holds a String");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Constant(Obj, "boxed")))), "a constant of type object holds a String");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Constant(Int, null)))), "a null constant of int, a value type");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Constant(new ArrayType(Int), new[] { 1 })))), "a constant of type int[] holds a Int32[]");
        AssertFinding(Wrap(b => b.Block(Use(b, b.Constant(enumT, "Monday")))), "holds a String");
        Assert.Empty(Findings(Wrap(b => b.Block(Use(b, b.Constant(enumT, 1)), Use(b, b.Constant(Str, null)), Use(b, b.Constant(Obj, null)), Use(b, b.Constant(Self, null))))));
        // A declaration's constants obey the same rule: a constant's value, a parameter's default.
        var b0 = new EmitBuilder();
        using var scope = b0.Family(EmitFamily.ProgramShell);
        var constant = b0.Stamp(new ConstDecl("F", Visibility.Public, b0.Constant(Int, "seven")));
        var method = MethodOf(b0, "M", isStatic: true, parameters: [ParamOf(b0, "p", Int, b0.Constant(Int, null))]);
        var type = TypeOf(b0, "C", constants: [constant], methods: [method]);
        var module = new EmitModule([], b0.Stamp(new ModuleDecl("M", [type], [])));
        AssertFinding(module, "a constant of type int holds a String");
        AssertFinding(module, "a null constant of int, a value type");
    }

    /// <summary>No two methods of a type share a signature; an overload by parameter type is fine.</summary>
    [Fact]
    public void TwoMethodsOfOneSignature_AreRefused_AndAnOverloadIsNot()
    {
        static EmitModule Methods(params (string Name, EmitType Parameter)[] methods)
        {
            var b = new EmitBuilder();
            using var scope = b.Family(EmitFamily.ProgramShell);
            var declared = methods.Select(m => MethodOf(b, m.Name, isStatic: true, parameters: [ParamOf(b, "p", m.Parameter)])).ToImmutableArray();
            return new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: declared)], [])));
        }
        Assert.Empty(Findings(Methods(("M", Int), ("M", Long), ("N", Int))));
        AssertFinding(Methods(("M", Int), ("M", Int)), "D7: two methods of the type have the signature M(int)");
    }

    /// <summary>The test hosts check every lowered tree in throwing mode (the plan's D7): this host carries the switch, under the spelling the shared audit asserts.</summary>
    [Fact]
    public void ThisTestHost_ChecksEveryLoweredTree()
    {
        Assert.Equal(WiseOwl.Cobol.Tests.Shared.Gate.GateLegAudit.CheckEmitTreeSwitch, EmitTreeChecker.TestHostSwitch);
        Assert.True(EmitTreeChecker.CheckedOnEveryLowering);
    }
}
