// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The refusals of a body's check that <see cref="EmitTreeCheckerTests"/> and <see cref="EmitDeclarationRulesTests"/> do not plant: each on a tree that breaks that rule, by the
/// finding's whole text. Two arms have no case, the "kind the checker has no rule for" of a switch case and of a pattern: those kinds are closed, so no such node can be made.
/// Below them, what each statement and expression that branches leaves definitely assigned.
/// </summary>
public sealed class EmitBodyRefusalTests
{
    private static readonly EmitType ActionT = new RuntimeType(new TypeRef("System.Runtime", "System", "Action", 0));
    private static readonly EmitType ArrayT = new RuntimeType(new TypeRef("System.Runtime", "System", "Array", 0));
    private static readonly EmitType Int128T = new PrimitiveType(Primitive.Int128);
    private static readonly ModuleType Rec = new("Prog.Rec");
    private static readonly MethodRef GetItem = new(ConsoleT, "get_Item", [Int], Int, false, 0, MethodRole.Getter, [], false);
    private static readonly MethodRef SetItem = new(ConsoleT, "set_Item", [Int, Int], VoidT, false, 0, MethodRole.Setter, [], false);

    private static ImmutableArray<ParameterDecl> Parameter(string name, EmitType type, EmitRefKind kind = EmitRefKind.None) =>
        [new ParameterDecl(name, type, Nullability.Oblivious, null, RefKind: kind) { Origin = EmitFamily.Display }];

    private static ImmutableArray<TypeDecl> RecordType(EmitBuilder b) => [TypeOf(b, "Rec", TypeDeclKind.RecordStruct, methods: [MethodOf(b, "Touch")])];

    /// <summary>A module whose one method evaluates <paramref name="value"/> over a local of each type the case needs.</summary>
    private static EmitModule Using(Func<EmitBuilder, EmitExpr> value) => Wrap(b => b.Block(Use(b, value(b))));

    private static Block Capturing(EmitBuilder b, params ImmutableArray<CapturedParameter> parameters) => b.Block(b.DisplayClass(b.NewEnvironment(), [], false, b.Block(), parameters));

    /// <summary>A module of a base class and a class derived from it, whose method <c>Run</c> calls <paramref name="name"/> on the base.</summary>
    private static EmitModule BaseCallOf(string name)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        var (derived, parent) = (new ModuleType("Derived"), new ModuleType("Base"));
        var call = b.BaseCall(derived, new MethodRef(parent, name, [], VoidT, false, 0));
        return new EmitModule([], b.Stamp(new ModuleDecl("M",
        [
            TypeOf(b, "Base", TypeDeclKind.Class, methods: [MethodOf(b, name) with { Slot = MethodSlot.Abstract }]),
            TypeOf(b, "Derived", methods: [MethodOf(b, "Run", body: b.Block(b.Do(call)))]) with { BaseType = parent },
        ], [])));
    }

    /// <summary>Each case's tree, by the text of the finding it is refused with.</summary>
    private static readonly Dictionary<string, Func<EmitModule>> Planted = new(StringComparer.Ordinal)
    {
        // ── constants ──
        ["a constant of type void"] = () => Using(b => b.Constant(VoidT, 1)),
        ["a null constant of this:Prog.Rec, a value type (its default is a DefaultValue)"] = () => Wrap(b => b.Block(Use(b, b.Constant(Rec, null))), extraTypes: RecordType),
        ["a null constant of ref int, a value type (its default is a DefaultValue)"] = () => Using(b => b.Constant(new ByRefType(Int, EmitRefKind.Ref), null)),

        // ── loops, handlers and declarations ──
        ["a while's condition is int, expected bool"] = () => Wrap(b => b.Block(b.While(K(b, 1), b.Block()))),
        ["a do-while's condition is int, expected bool"] = () => Wrap(b => b.Block(b.DoWhile(b.Block(), K(b, 1)))),
        ["a for's condition is int, expected bool"] = () => Wrap(b =>
        {
            var i = b.NewLocal("i", Int);
            return b.Block(b.For([b.LocalDecl(i, K(b, 0))], K(b, 1), b.PostIncrement(i), b.Block()));
        }),
        ["a for declares no variable"] = () => Wrap(b => b.Block(b.For([], b.Constant(Bool, true), b.Call(WriteLine, null, b.Constant(Str, "x")), b.Block()))),
        ["closure environment 0 is declared twice"] = () => Wrap(b =>
        {
            var i = b.NewLocal("i", Int);
            int environment = b.NewEnvironment();
            return b.Block(b.DisplayClass(environment, [], false, b.Block(
                b.For([b.LocalDecl(i, K(b, 0))], b.Constant(Bool, true), b.PostIncrement(i), b.Block()) with { Environment = environment })));
        }),
        ["closure environment 1 is declared twice"] = () => Wrap(b =>
        {
            b.NewEnvironment();
            int environment = b.NewEnvironment();
            return b.Block(b.DisplayClass(environment, [], false, b.Block(b.DisplayClass(environment, [], false, b.Block()))));
        }),
        ["the variable of a catch of System.Runtime:System.Exception is string, expected System.Runtime:System.Exception"] = () =>
            Wrap(b => b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, b.NewLocal("e", Str), null, b.Block())]))),
        ["local 'caught' is declared twice"] = () => Wrap(b =>
        {
            var caught = b.NewLocal("caught", ExceptionT);
            return b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, caught, null, b.Block()), b.Catch(ExceptionT, caught, null, b.Block())]));
        }),
        ["local 'given' is declared twice"] = () => Wrap(b =>
        {
            var given = b.NewLocal("given", Int);
            return b.Block(b.LocalDecl(given), Use(b, b.OutDeclaration(given)));
        }),
        ["local 'tested' is declared twice"] = () => Wrap(b =>
        {
            var tested = b.NewLocal("tested", Str);
            return b.Block(b.LocalDecl(tested), Use(b, b.IsPattern(b.Constant(Str, "s"), b.PropertyPattern(), tested)));
        }),
        ["B22: the catch variable 'x' is declared in the scope of the local 'x', which an enclosing declaration space of the same function declares (C# CS0136)"] = () =>
            Wrap(b => b.Block(b.LocalDecl(b.NewLocal("x", Int)), b.Try(b.Block(), [b.Catch(ExceptionT, b.NewLocal("x", ExceptionT), null, b.Block())]))),
        ["B22: the captured variable 'x' is declared in the declaration space of the local 'x' (C# CS0128)"] = () =>
            Wrap(b => b.Block(b.LocalDecl(b.NewLocal("x", Int)), b.DisplayClass(b.NewEnvironment(), [b.NewLocal("x", Int)], false, b.Block()))),
        ["B22: the out variable 'x' is declared in the declaration space of the local 'x' (C# CS0128)"] = () =>
            Wrap(b => b.Block(b.LocalDecl(b.NewLocal("x", Int)), Use(b, b.OutDeclaration(b.NewLocal("x", Int))))),
        ["B22: the pattern variable 'x' is declared in the declaration space of the local 'x' (C# CS0128)"] = () =>
            Wrap(b => b.Block(b.LocalDecl(b.NewLocal("x", Int)), Use(b, b.IsPattern(b.Constant(Str, "s"), b.PropertyPattern(), b.NewLocal("x", Str))))),
        ["B22: the local 'x' is named where the parameter 'x' of a nested function is in scope: the printed name would be that variable's"] = () => Wrap(b =>
        {
            var x = b.NewLocal("x", Int);
            return b.Block(b.LocalDecl(x, K(b, 1)), b.LocalFunctionDecl(b.NewLocalFunction("f", Int), [ParamOf(b, "x", Int)], b.Block(b.Return(b.Load(b.LocalAt(x))))));
        }),

        // ── closure environments and captured parameters ──
        ["captured variable 'held' is declared twice"] = () => Wrap(b =>
        {
            var held = b.NewLocal("held", Int);
            return b.Block(b.LocalDecl(held), b.DisplayClass(b.NewEnvironment(), [held], false, b.Block()));
        }),
        ["captured variable 'p' is declared twice"] = () => Wrap(b =>
        {
            var held = b.NewLocal("p", Int);
            return b.Block(b.LocalDecl(held with { Name = "q" }), b.DisplayClass(b.NewEnvironment(), [], false, b.Block(), [b.Stamp(new CapturedParameter(0, held))]));
        }, parameters: Parameter("p", Int)),
        ["B21: the captured parameter 0 is string, expected int"] = () =>
            Wrap(b => Capturing(b, b.Stamp(new CapturedParameter(0, b.NewLocal("p", Str)))), parameters: Parameter("p", Int)),
        ["B21: the by-reference parameter 'p' is captured"] = () =>
            Wrap(b => Capturing(b, b.Stamp(new CapturedParameter(0, b.NewLocal("p", Int)))), parameters: Parameter("p", Int, EmitRefKind.Ref)),
        ["B21: the parameter 'p' is captured twice"] = () =>
            Wrap(b => Capturing(b, b.Stamp(new CapturedParameter(0, b.NewLocal("p", Int))), b.Stamp(new CapturedParameter(0, b.NewLocal("p", Int)))), parameters: Parameter("p", Int)),
        ["closure environment 7 is not in scope"] = () => Wrap(b => b.Block(Use(b, b.Lambda(7, [], b.Block(b.Return(K(b, 1))), FuncOfInt, isStatic: false)))),

        // ── local functions ──
        ["B15: the local function 'f' is declared twice"] = () => Wrap(b =>
        {
            var f = b.NewLocalFunction("f", VoidT);
            return b.Block(b.LocalFunctionDecl(f, [], b.Block()), b.LocalFunctionDecl(f, [], b.Block()));
        }),
        ["B15: the local function name 'a b' is no C# identifier"] = () => Wrap(b => b.Block(b.LocalFunctionDecl(b.NewLocalFunction("a b", VoidT), [], b.Block()))),
        ["B15: the local function 'f' uses this of the record struct Rec"] = () =>
        {
            var b = new EmitBuilder();
            using var scope = b.Family(EmitFamily.ProgramShell);
            var self = new ModuleType("Rec");
            var body = b.Block(b.LocalFunctionDecl(b.NewLocalFunction("f", self), [], b.Block(b.Return(b.Load(b.ThisAt(self))))));
            return new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "Rec", TypeDeclKind.RecordStruct, methods: [MethodOf(b, "Run", body: body)])], [])));
        },
        ["B15: the call names the local function 0 as 'g':int, declared 'f':int"] = () => Wrap(b =>
        {
            var f = b.NewLocalFunction("f", Int);
            return b.Block(b.LocalFunctionDecl(f, [], b.Block(b.Return(K(b, 1)))), b.Do(b.CallLocal(f with { Name = "g" })));
        }),
        ["B19: the enclosing method has no parameter 2 (it has 1)"] = () => Wrap(b =>
            b.Block(b.LocalFunctionDecl(b.NewLocalFunction("f", Int), [], b.Block(b.Return(b.Load(b.EnclosingParamAt(2, "n", Int)))))), parameters: Parameter("n", Int)),
        ["the enclosing method's parameter 0 is string, expected int"] = () => Wrap(b =>
            b.Block(b.LocalFunctionDecl(b.NewLocalFunction("f", Str), [], b.Block(b.Return(b.Load(b.EnclosingParamAt(0, "n", Str)))))), parameters: Parameter("n", Int)),

        // ── places ──
        ["parameter 0 is string, expected int"] = () => Wrap(b => b.Block(Use(b, b.Load(b.ParamAt(0, "p", Str)))), parameters: Parameter("p", Int)),
        ["this is this:Prog.Rec, expected this:Prog"] = () => Wrap(b => b.Block(Use(b, b.Load(b.ThisAt(Rec)))), extraTypes: RecordType),
        ["an array index is string, expected an integer"] = () => Using(b => b.Load(b.ElementAt(b.NewArray(Int, K(b, 1)), b.Constant(Str, "0")))),
        ["an array index is this:Prog, expected an integer"] = () => Using(b => b.Load(b.ElementAt(b.NewArray(Int, K(b, 1)), b.Load(b.ThisAt(Self))))),
        ["an array length is Int128, expected an integer"] = () => Using(b => b.NewArray(Int, b.Constant(Int128T, (Int128)1))),
        ["a declaring address is an out address of a local, not a Ref address of a LocalPlace"] = () => Wrap(b =>
        {
            var given = b.NewLocal("given", Int);
            return b.Block(b.LocalDecl(given, K(b, 1)), Use(b, b.OutDeclaration(given) with { Kind = EmitRefKind.Ref }));
        }),
        ["the address of a place is not a by-value reference"] = () => Wrap(b =>
        {
            var given = b.NewLocal("given", Int);
            return b.Block(b.LocalDecl(given, K(b, 1)), Use(b, b.AddressOf(b.LocalAt(given), EmitRefKind.None)));
        }),

        // ── calls, references and initializers ──
        ["B17: the base call of 'M' stands in no declared type"] = () =>
        {
            var module = BaseCallOf("M");
            var body = module.Declaration.Types[1].Methods[0].Body!;
            return module with { Units = [new EmitUnit("u", body)] };
        },
        ["B17: the base call names the abstract method 'M' (CS0205)"] = () => BaseCallOf("M"),
        ["an array element is string, expected int"] = () => Using(b => b.ArrayInit(Int, b.Constant(Str, "1"))),
        ["property 'P' is set by a clone but is not init-only"] = () => Using(b => b.CloneWith(b.Load(b.ThisAt(Self)), b.PropertyInit(PropertyOf(Self, Int, initOnly: false), K(b, 1)))),
        ["property 'P' has no setter"] = () => Using(b => b.ObjectInit(b.New(new CtorRef(ExceptionT, [])), b.PropertyInit(PropertyOf(ExceptionT, Int) with { Setter = null }, K(b, 1)))),
        ["the value of property 'P' is string, expected int"] = () => Using(b => b.ObjectInit(b.New(new CtorRef(ExceptionT, [])), b.PropertyInit(PropertyOf(ExceptionT, Int), b.Constant(Str, "1")))),
        ["the value of field 'F' is string, expected int"] = () =>
            Using(b => b.ObjectInit(b.New(new CtorRef(ExceptionT, [])), b.FieldInit(new FieldRef(ExceptionT, "F", Int, false), b.Constant(Str, "1")))),
        ["B1: property 'P' is declared auto-implemented int with get_P and set_P, and referenced otherwise"] = () =>
        {
            var b = new EmitBuilder();
            using var scope = b.Family(EmitFamily.ProgramShell);
            var self = new ModuleType("Rec");
            var body = b.Block(Use(b, b.ObjectInit(b.New(new CtorRef(self, [])), b.PropertyInit(PropertyOf(self, Long), b.Constant(Long, 1L)))));
            var type = b.Stamp(new TypeDecl("Rec", TypeDeclKind.RecordStruct, Visibility.Public, [],
                [b.Stamp(new AutoPropertyDecl("P", Int, Nullability.Oblivious, false, Visibility.Public)), MethodOf(b, "Run", body: body)], []));
            return new EmitModule([], b.Stamp(new ModuleDecl("M", [type], [])));
        },

        // ── conversions and operators ──
        ["a numeric conversion from string to int (decimal, Int128 and UInt128 convert through their operator methods)"] = () =>
            Using(b => b.Convert(b.Constant(Str, "1"), Int, ConversionKind.NumericWiden)),
        ["an unbox of string, which is not object"] = () => Using(b => b.Convert(b.Constant(Str, "1"), Int, ConversionKind.Unbox)),
        ["'op_Implicit' is no conversion operator (static, one parameter)"] = () =>
            Using(b => b.Convert(b.Constant(Long, 1L), Int128T, ConversionKind.UserDefined, userMethod: new MethodRef(Int128T, "op_Implicit", [Long, Long], Int128T, true, 0))),
        ["the result of 'op_Implicit' is Int128, expected int"] = () =>
            Using(b => b.Convert(b.Constant(Long, 1L), Int, ConversionKind.UserDefined, userMethod: new MethodRef(Int128T, "op_Implicit", [Long], Int128T, true, 0))),
        ["Add of bool"] = () => Using(b => b.Binary(BinaryOp.Add, b.Constant(Bool, true), b.Constant(Bool, true))),
        ["AndAlso of 1 operand(s)"] = () => Using(b => b.Logical(LogicalOp.AndAlso, b.Constant(Bool, true), b.Constant(Bool, true)) with { Operands = [b.Constant(Bool, true)] }),
        ["the first operand of OrElse is int, expected bool"] = () => Using(b => b.Logical(LogicalOp.OrElse, K(b, 1), b.Constant(Bool, true))),
        ["a conditional's condition is int, expected bool"] = () => Using(b => b.Conditional(K(b, 1), K(b, 1), K(b, 2))),
        ["the false arm of a conditional is string, expected int"] = () => Using(b => b.Conditional(b.Constant(Bool, true), K(b, 1), b.Constant(Str, "2"))),
        ["the right of ?? is object, expected string"] = () => Using(b => b.Coalesce(b.Call(WriteLine with { Name = "ReadLine", ParameterTypes = [], ReturnType = Str }, null), b.Default(Obj))),
        ["a compound assignment's getter set_Item is no getter"] = () => Wrap(b => b.Block(b.Do(b.IndexerCompound(b.Default(ConsoleT), SetItem, SetItem, K(b, 0), BinaryOp.Add, K(b, 1))))),
        ["a compound assignment's setter get_Item is no setter"] = () => Wrap(b => b.Block(b.Do(b.IndexerCompound(b.Default(ConsoleT), GetItem, GetItem, K(b, 0), BinaryOp.Add, K(b, 1))))),
        ["an increment of a ElementPlace, which is no local, parameter or captured variable"] = () =>
            Wrap(b => b.Block(b.Do(b.Stamp(new PostIncrement(b.ElementAt(b.NewArray(Int, K(b, 1)), K(b, 0))))))),
        ["an increment of a variable of type string, which is no int or long"] = () => Wrap(b =>
        {
            var s = b.NewLocal("s", Str);
            return b.Block(b.LocalDecl(s, b.Constant(Str, "x")), b.Do(b.PostIncrement(s)));
        }),
        ["a concatenation of no strings"] = () => Using(b => b.Stamp(new StringConcat([]))),
        ["a concatenated part is int, expected string"] = () => Using(b => b.Stamp(new StringConcat([b.Constant(Str, "x"), K(b, 1)]))),

        // ── patterns ──
        ["a property pattern tests a value of type int, which is no reference"] = () => Using(b => b.IsPattern(K(b, 1), b.PropertyPattern())),
        ["a designation follows a pattern other than a property pattern or a var pattern"] = () =>
            Using(b => b.IsPattern(K(b, 1), b.ConstantPattern(K(b, 1)), b.NewLocal("d", Int))),
        ["the designation 'd' is object, expected string"] = () => Using(b => b.IsPattern(b.Constant(Str, "s"), b.PropertyPattern(), b.NewLocal("d", Obj))),
        ["a relational pattern's bound is long, expected int"] = () => Using(b => b.IsPattern(K(b, 1), b.RelationalPattern(BinaryOp.Less, b.Constant(Long, 1L)))),

        // ── lambdas and method groups ──
        ["B4: a lambda of a void delegate returns a value"] = () => Using(b => b.Lambda(null, [], b.Block(b.Return(K(b, 1))), ActionT, isStatic: true)),
        ["B4: a lambda of a delegate returning int returns no value"] = () => Using(b => b.Lambda(null, [], b.Block(b.Return()), FuncOfInt, isStatic: true)),
        ["B4: the lambda's delegate type string is no runtime delegate"] = () => Using(b => b.Lambda(null, [], b.Block(), Str, isStatic: true)),
        ["B5: the method group Touch is a virtual slot of this:Prog.V, which a delegate binds by ldvirtftn"] = () => Wrap(b =>
            b.Block(Use(b, b.MethodGroup(new MethodRef(new ModuleType("Prog.V"), "Touch", [], VoidT, false, 0), ActionT, b.Default(new ModuleType("Prog.V"))))),
            extraTypes: b => [TypeOf(b, "V", TypeDeclKind.Class, methods: [MethodOf(b, "Touch") with { Slot = MethodSlot.Virtual }])]),
        ["the receiver of the method group Touch is this:Prog, expected this:Prog.Rec"] = () => Wrap(b =>
            b.Block(Use(b, b.MethodGroup(new MethodRef(Rec, "Touch", [], VoidT, false, 0), ActionT, b.Load(b.ThisAt(Self))))), extraTypes: RecordType),
        ["B5: the method group Empty is generic"] = () => Using(b => b.MethodGroup(new MethodRef(ArrayT, "Empty", [], VoidT, true, 1), ActionT)),
    };

    private static PropertyRef PropertyOf(EmitType type, EmitType value, bool initOnly = false) =>
        new(type, "P", value, new MethodRef(type, "get_P", [], value, false, 0), new MethodRef(type, "set_P", [value], VoidT, false, 0), initOnly);

    public static TheoryData<string> Messages() => [.. Planted.Keys];

    [Theory]
    [MemberData(nameof(Messages))]
    public void ABodyThatBreaksTheRule_IsRefused_ByThisText(string message) =>
        Assert.Contains(message, EmitTreeChecker.Check(Planted[message]()).Select(f => f.Message));

    // ── what a case guard may be (B7) ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The expressions C# folds (ECMA-334 clause 12.23) that a switch's guard may not be, by operator; and a boxing, a call and a read, which it does not.</summary>
    private static readonly Dictionary<string, (Func<EmitBuilder, EmitExpr> Guard, bool Folds)> Guards = new(StringComparer.Ordinal)
    {
        ["a negation"] = (b => b.Unary(UnaryOp.Not, b.Constant(Bool, false)), true),
        ["a conditional"] = (b => b.Conditional(b.Constant(Bool, true), b.Constant(Bool, true), b.Constant(Bool, false)), true),
        ["a comparison of a converted constant"] = (b => b.Binary(BinaryOp.Equal, b.Convert(K(b, 1), Long, ConversionKind.NumericWiden), b.Constant(Long, 1L)), true),
        ["a comparison of concatenated constants"] = (b => b.Call(RuntimeRefs.String.op_Equality, null, b.Stamp(new StringConcat([b.Constant(Str, "a"), b.Constant(Str, "b")])), b.Constant(Str, "ab")), true),
        ["a comparison of a boxed constant"] = (b => b.Binary(BinaryOp.Equal, b.Convert(K(b, 1), Obj, ConversionKind.Box), b.Convert(K(b, 1), Obj, ConversionKind.Box)), false),
        ["a comparison of a parsed text"] = (b => b.Binary(BinaryOp.Equal, b.Call(Parse, null, b.Constant(Str, "1")), K(b, 1)), false),
    };

    public static TheoryData<string> GuardNames() => [.. Guards.Keys];

    [Theory]
    [MemberData(nameof(GuardNames))]
    public void ACaseGuard_IsNoConstantExpression(string name)
    {
        var (guard, folds) = Guards[name];
        var module = Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection([b.GuardCase(guard(b))], b.Block())])));
        Assert.Equal(folds ? ["B7: a case guard is a constant (a true guard takes every later case, CS8120)"] : [], EmitTreeChecker.Check(module).Select(f => f.Message));
    }

    // ── what a branch leaves definitely assigned (ECMA-334 §9.4.4) ───────────────────────────────────────────────────────────────────────────

    private static EmitStmt Set(EmitBuilder b, Local v) => b.Do(b.Store(b.LocalAt(v), K(b, 1)));
    private static EmitExpr Setting(EmitBuilder b, Local v) => b.Store(b.LocalAt(v), K(b, 1));
    private static EmitExpr Yes(EmitBuilder b) => b.Constant(Bool, true);

    /// <summary>Each construct over the unassigned local <c>v</c>, and whether <c>v</c> is definitely assigned after it.</summary>
    private static readonly Dictionary<string, (Func<EmitBuilder, Local, EmitStmt> Statement, bool Assigns)> Flows = new(StringComparer.Ordinal)
    {
        ["an if whose other arm returns"] = ((b, v) => b.If(Yes(b), b.Block(Set(b, v)), b.Block(b.Return())), true),
        ["an if whose then arm returns"] = ((b, v) => b.If(Yes(b), b.Block(b.Return()), b.Block(Set(b, v))), true),
        ["a while's condition"] = ((b, v) => b.While(b.Binary(BinaryOp.Equal, Setting(b, v), K(b, 1)), b.Block()), true),
        ["a do-while's body"] = ((b, v) => b.DoWhile(b.Block(Set(b, v)), Yes(b)), true),
        ["a for's body"] = ((b, v) =>
        {
            var i = b.NewLocal("i", Int);
            return b.For([b.LocalDecl(i, K(b, 0))], Yes(b), b.PostIncrement(i), b.Block(Set(b, v)));
        }, false),
        ["a for's step"] = ((b, v) => b.For([b.LocalDecl(b.NewLocal("i", Int), K(b, 0))], Yes(b), Setting(b, v), b.Block()), false),
        ["a loop with no exit"] = ((b, v) => b.Loop(b.Block()), true),
        ["a throw"] = ((b, v) => b.Block(b.Throw(b.New(new CtorRef(ExceptionT, [])))), true),
        ["a switch with a default, every section"] = ((b, v) => b.Switch(K(b, 1), [b.Section([1], b.Block(Set(b, v))), b.Section([2], b.Block(b.Return()))], b.Block(Set(b, v))), true),
        ["a switch with a default, one section"] = ((b, v) => b.Switch(K(b, 1), [b.Section([1], b.Block(Set(b, v))), b.Section([2], b.Block())], b.Block(Set(b, v))), false),
        ["a switch with no default"] = ((b, v) => b.Switch(K(b, 1), [b.Section([1], b.Block(Set(b, v)))]), false),
        ["a switch of a default alone"] = ((b, v) => b.Switch(K(b, 1), [], b.Block(Set(b, v))), true),
        ["a try's body and its catch"] = ((b, v) => b.Try(b.Block(Set(b, v)), [b.Catch(ExceptionT, null, null, b.Block(Set(b, v)))]), true),
        ["a try's body alone"] = ((b, v) => b.Try(b.Block(Set(b, v)), [b.Catch(ExceptionT, null, null, b.Block())]), false),
        ["a try's body where the catch leaves"] = ((b, v) => b.Try(b.Block(Set(b, v)), [b.Catch(ExceptionT, null, null, b.Block(b.Rethrow()))]), true),
        ["a catch's use of what the body assigned"] = ((b, v) => b.Try(b.Block(Set(b, v)), [b.Catch(ExceptionT, null, null, b.Block(Use(b, b.Load(b.LocalAt(v))), Set(b, v)))]), false),
        ["a finally"] = ((b, v) => b.Try(b.Block(), [b.Catch(ExceptionT, null, null, b.Block())], b.Block(Set(b, v))), true),
        ["a try's body with an empty finally"] = ((b, v) => b.Try(b.Block(Set(b, v)), [], b.Block()), true),
        ["a finally that does not complete"] = ((b, v) => b.Try(b.Block(), [], b.Block(b.Throw(b.New(new CtorRef(ExceptionT, []))))), true),
        ["a try's body that does not complete, with a finally"] = ((b, v) => b.Try(b.Block(b.Return()), [], b.Block()), true),
        ["both arms of a conditional"] = ((b, v) => Use(b, b.Conditional(Yes(b), Setting(b, v), Setting(b, v))), true),
        ["one arm of a conditional"] = ((b, v) => Use(b, b.Conditional(Yes(b), Setting(b, v), K(b, 2))), false),
        ["an arm of a conditional whose other throws"] = ((b, v) => Use(b, b.Conditional(Yes(b), Setting(b, v), b.ThrowExpr(b.New(new CtorRef(ExceptionT, [])), Int))), true),
        ["the right of ??"] = ((b, v) => Use(b, b.Coalesce(b.Default(Str), b.Conditional(b.Binary(BinaryOp.Equal, Setting(b, v), K(b, 1)), b.Constant(Str, "a"), b.Constant(Str, "b")))), false),
        ["every arm of a switch expression"] = ((b, v) => Use(b, b.SwitchExpr(K(b, 1), [b.SwitchArm(b.ConstantPattern(K(b, 1)), Setting(b, v))], Setting(b, v))), true),
        ["one arm of a switch expression"] = ((b, v) => Use(b, b.SwitchExpr(K(b, 1), [b.SwitchArm(b.ConstantPattern(K(b, 1)), Setting(b, v))], K(b, 2))), false),
        ["the default of a switch expression"] = ((b, v) => Use(b, b.SwitchExpr(K(b, 1), [b.SwitchArm(b.ConstantPattern(K(b, 1)), K(b, 2))], Setting(b, v))), false),
        ["two gotos to one label, one before the store"] = ((b, v) =>
        {
            var done = b.NewLabel("done");
            return b.Block(b.If(Yes(b), b.Block(b.Goto(done))), Set(b, v), b.If(Yes(b), b.Block(b.Goto(done))), b.Label(done));
        }, false),
        ["two gotos to one label, each after the store"] = ((b, v) =>
        {
            var done = b.NewLabel("done");
            return b.Block(Set(b, v), b.If(Yes(b), b.Block(b.Goto(done))), b.Goto(done), b.Label(done));
        }, true),
        ["a goto to a label passed"] = ((b, v) =>
        {
            var again = b.NewLabel("again");
            return b.Block(b.Label(again), Set(b, v), b.If(Yes(b), b.Block(b.Goto(again))));
        }, true),
    };

    public static TheoryData<string> FlowNames() => [.. Flows.Keys];

    [Theory]
    [MemberData(nameof(FlowNames))]
    public void AConstruct_LeavesALocalAssigned_WhereEveryWayThroughItAssignsIt(string name)
    {
        var (statement, assigns) = Flows[name];
        var module = Wrap(b =>
        {
            var v = b.NewLocal("v", Int);
            return b.Block(b.LocalDecl(v), statement(b, v), b.LocalDecl(b.NewLocal("after", Int), b.Load(b.LocalAt(v))));
        });
        bool refused = name == "a catch's use of what the body assigned" || !assigns;
        Assert.Equal(refused ? ["local 'v' is read before it is definitely assigned"] : [], EmitTreeChecker.Check(module).Select(f => f.Message));
    }

    /// <summary>A catch variable is assigned in its filter and its body, and an <c>out</c> address assigns the local it names.</summary>
    [Fact]
    public void ACatchVariable_AndAnOutArgument_AreAssigned()
    {
        var tryParse = new MethodRef(Int, "TryParse", [Str, new ByRefType(Int, EmitRefKind.Out)], Bool, true, 0);
        Assert.Empty(EmitTreeChecker.Check(Wrap(b =>
        {
            var (e, n) = (b.NewLocal("e", ExceptionT), b.NewLocal("n", Int));
            return b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, e, b.IsNull(b.Load(b.LocalAt(e)), negated: true), b.Block(Use(b, b.Load(b.LocalAt(e)))))]),
                b.While(b.Call(tryParse, null, b.Constant(Str, "7"), b.OutDeclaration(n)), b.Block(Use(b, b.Load(b.LocalAt(n))))));
        })));
    }

    /// <summary>What a lambda and a local function read of an environment in scope is assigned where each is made.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ANestedBody_ReadsACapturedVariable_AssignedWhereItIsMade(bool assigned)
    {
        EmitModule Nested(bool lambda) => Wrap(b =>
        {
            int environment = b.NewEnvironment();
            var held = b.NewLocal("held", Int);
            var body = b.Block(b.Return(b.Load(b.Captured(environment, held))));
            EmitStmt nested = lambda ? Use(b, b.Lambda(environment, [], body, FuncOfInt, isStatic: false)) : b.LocalFunctionDecl(b.NewLocalFunction("f", Int), [], body);
            return b.Block(b.DisplayClass(environment, [held], false, assigned ? b.Block(b.Do(b.Store(b.Captured(environment, held), K(b, 1))), nested) : b.Block(nested)));
        });
        Assert.Equal(assigned ? [] : ["captured variable 'held' is read by a lambda made before it is definitely assigned"], EmitTreeChecker.Check(Nested(lambda: true)).Select(f => f.Message));
        Assert.Equal(assigned ? [] : ["captured variable 'held' is read before it is definitely assigned"], EmitTreeChecker.Check(Nested(lambda: false)).Select(f => f.Message));
    }

    /// <summary>The <c>out</c> parameter of a method, unassigned at a return, at the body's end and where it is read; and a lambda's return, which owes none.</summary>
    [Fact]
    public void AnOutParameter_IsAssigned_BeforeItIsReadAndWhenTheMethodReturns()
    {
        static IEnumerable<string> Of(Func<EmitBuilder, Block> body) => EmitTreeChecker.Check(Wrap(body, parameters: Parameter("o", Int, EmitRefKind.Out))).Select(f => f.Message);
        static EmitStmt Assign(EmitBuilder b) => b.Do(b.Store(b.ParamAt(0, "o", Int), K(b, 1)));
        Assert.Equal(["the out parameter 'o' is not definitely assigned at a return"], Of(b => b.Block(b.Return())));
        Assert.Equal(["the out parameter 'o' is not definitely assigned at the end of the body"], Of(b => b.Block()));
        Assert.Equal(["the out parameter 'o' is read before it is definitely assigned"], Of(b => b.Block(Use(b, b.Load(b.ParamAt(0, "o", Int))), Assign(b))));
        Assert.Empty(Of(b => b.Block(Assign(b), Use(b, b.Load(b.ParamAt(0, "o", Int))), Use(b, b.Lambda(null, [], b.Block(b.Return()), ActionT, isStatic: true)))));
    }

    /// <summary>A goto that leaves the innermost of two finallys, though not the outer one, is refused; one inside a finally's own block is not, nor one in a catch.</summary>
    [Fact]
    public void AGoto_StaysInTheFinallyItStandsIn()
    {
        static IEnumerable<string> Of(Func<EmitBuilder, LabelRef, Block> body) => EmitTreeChecker.Check(Wrap(b => body(b, b.NewLabel("l")))).Select(f => f.Message);
        Assert.Equal(["goto 'l' leaves a finally block"],
            Of((b, l) => b.Block(b.Try(b.Block(), [], b.Block(b.Try(b.Block(), [], b.Block(b.Goto(l))), b.Label(l))))));
        Assert.Empty(Of((b, l) => b.Block(b.Try(b.Block(), [], b.Block(b.Goto(l), b.Label(l))))));
        Assert.Empty(Of((b, l) => b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, null, null, b.Block(b.Goto(l)))]), b.Label(l))));
    }
}
