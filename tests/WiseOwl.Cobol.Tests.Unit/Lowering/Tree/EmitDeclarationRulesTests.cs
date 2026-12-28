// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The declaration rules of <c>EmitDeclarationChecker</c> (kb/Work PB6848, the narrowing decision of review round 5; DESIGN-emit-tree.md §6, the table). Every property of
/// every declaration node has a rule row or a "none: why" row (<see cref="EveryDeclarationProperty_HasARuleRowOrANoRuleRow"/>, by reflection, so a property added to a
/// node arrives with its rules); every rule is red on a module that breaks exactly it, the finding naming the rule by its id (the design doc's table is held to the
/// same ids by the doc audit, scripts/docchecks/design.py); and a module that keeps every rule (the shapes the pilot declares) is clean.
/// </summary>
public sealed class EmitDeclarationRulesTests
{
    private static readonly RuntimeType Disposable = new(new TypeRef("System.Runtime", "System", "IDisposable", 0));
    private static readonly RuntimeType Equatable = new(new TypeRef("System.Runtime", "System", "IEquatable`1", 1));
    private static readonly RuntimeType NullableT = new(new TypeRef("System.Runtime", "System", "Nullable`1", 1));
    private static readonly RuntimeType Obsolete = new(new TypeRef("System.Runtime", "System", "ObsoleteAttribute", 0));
    private static readonly MethodRef OptionalText = new(ConsoleT, "Opt", [Int, Str], VoidT, true, 0, MethodRole.Ordinary, [new ParameterDefault(1, "s", null)], false);
    private static readonly MethodRef SumParams = new(ConsoleT, "Sum", [new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "ReadOnlySpan`1", 1)), [Int])], VoidT, true, 0, MethodRole.Ordinary, [], true);
    private static readonly EmitType InvalidOperation = new RuntimeType(new TypeRef("System.Runtime", "System", "InvalidOperationException", 0));
    private static readonly EmitType ActionT = new RuntimeType(new TypeRef("System.Runtime", "System", "Action", 0));
    private static readonly EmitType DecimalT = new PrimitiveType(Primitive.Decimal);
    private static readonly EmitType DoubleT = new PrimitiveType(Primitive.Double);
    private static readonly EmitType FuncOfLong = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`1", 1)), [Long]);
    private static readonly EmitType ActionOfLongs = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Action`1", 1)), [new ArrayType(Long)]);
    private static readonly EmitType FuncOfIntToLong = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, Long]);
    private static readonly EmitType PredicateOfInt = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Predicate`1", 1)), [Int]);
    private static readonly EmitType ComparisonOfLong = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Comparison`1", 1)), [Long]);
    private static readonly EmitType FuncOfIntToInt = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, Int]);
    private static readonly EmitType FuncOfIntToNullableLong = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, new NullableType(Long)]);

    /// <summary>B2's sound counterpart: at a typed target (a local's initializer, a store, a return, an array element) C# applies the conversion the tree states, so there an
    /// implicit conversion is legal.</summary>
    [Fact]
    public void AnImplicitConversion_AtATypedTarget_IsClean()
    {
        var module = Wrap(b =>
        {
            var l = b.NewLocal("l", Long);
            var a = b.NewLocal("a", new ArrayType(Long));
            return b.Block(
                b.LocalDecl(l, b.Convert(K(b, 1), Long, ConversionKind.NumericWiden, isImplicit: true)),
                b.Do(b.Store(b.LocalAt(l), b.Convert(K(b, 2), Long, ConversionKind.NumericWiden, isImplicit: true))),
                b.LocalDecl(a, b.ArrayInit(Long, b.Convert(K(b, 3), Long, ConversionKind.NumericWiden, isImplicit: true))),
                b.Return(b.Convert(K(b, 4), Long, ConversionKind.NumericWiden, isImplicit: true)));
        }, ret: Long, isStatic: true);
        Assert.Empty(EmitTreeChecker.Check(module));
    }

    /// <summary>A module of the types <paramref name="build"/> makes, every node under one family, named so its namespace is the one <see cref="EmitTreeSamples.CSharpErrors"/> compiles in.</summary>
    private static EmitModule Module(Func<EmitBuilder, ImmutableArray<TypeDecl>> build)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        return new EmitModule([], b.Stamp(new ModuleDecl("T", build(b), [])));
    }

    private static ModuleType M(string name) => new(name);

    /// <summary>A type of <paramref name="kind"/> whose members are <paramref name="members"/>, in that order (kb/Work PB6912: the published record's shapes).</summary>
    private static TypeDecl RecordOf(EmitBuilder b, string name, TypeDeclKind kind, params EmitMember[] members) =>
        b.Stamp(new TypeDecl(name, kind, Visibility.Public, [], [.. members], []));

    /// <summary>A public instance auto-implemented property <c>{ get; set; }</c>.</summary>
    private static AutoPropertyDecl Auto(EmitBuilder b, string name, EmitType type) => b.Stamp(new AutoPropertyDecl(name, type, Nullability.Oblivious, false, Visibility.Public));

    /// <summary>The setter of <paramref name="type"/>'s <c>int P { get; set; }</c>.</summary>
    private static MethodRef SetP(EmitType type) => new(type, "set_P", [Int], VoidT, false, 0, MethodRole.Setter, [], false);

    private static AttributeUse Attribute(EmitBuilder b, EmitType type, ImmutableArray<EmitType> parameters, params EmitExpr[] args) =>
        b.Stamp(new AttributeUse(new CtorRef(type, parameters), [.. args], []));

    /// <summary>A by-reference parameter (kb/Work PB6912), <c>ref</c> unless <paramref name="kind"/> says otherwise.</summary>
    private static ParameterDecl RefOf(EmitBuilder b, string name, EmitType type, EmitRefKind kind = EmitRefKind.Ref, Constant? defaultValue = null, bool isParams = false) =>
        b.Stamp(new ParameterDecl(name, type, Nullability.Oblivious, defaultValue, isParams, kind));

    /// <summary>Each rule's planted defect: the rule id (a letter suffix is a further form of the same rule) and a fragment of the finding.</summary>
    public static TheoryData<string, string> Rules() => new()
    {
        { "D1", "two types of the module have this name" },
        { "D2", "a top-level type is private" },
        { "D3", "'class' is no C# identifier" },
        { "D3b", "'a b' is no C# identifier" },
        { "D3c", "'1p' is no C# identifier" },
        { "D4", "is listed twice" },
        { "D4b", "is generic and named without its arguments" },
        { "D4c", "a static class implements an interface" },
        { "D5", "instance method 'Run' in a static class" },
        { "D5b", "instance property 'P' in a static class" },
        { "D6", "shares its name with a field of the type" },
        { "D6b", "has its type's own name" },
        { "D6c", "has the name of a property's accessor" },
        { "D7", "two methods of the type have the signature Run(int)" },
        { "D8", "a record struct declares 'ToString'" },
        { "D9", "the record struct contains itself" },
        { "D9b", "the record struct contains itself" },
        { "D10", "the field void holds void" },
        { "D10b", "holds a by-ref" },
        { "D10c", "holds the static class U" },
        { "D10d", "holds a generic parameter" },
        { "D10e", "holds a generic runtime type named without its arguments" },
        { "D11", "is a value type with a nullability annotation" },
        { "D11b", "the type argument long? of the value's type System.Runtime:System.Func`2<int, long?>" },
        { "D12", "two parameters are named 'a'" },
        { "D12b", "has a default of long" },
        { "D12c", "has no default but follows one that has" },
        { "D12e", "the parameter array 'rest' is not the last parameter" },
        { "D12f", "the parameter array 'rest' long is no one-dimensional array" },
        { "D12g", "the parameter array 'rest' has a default" },
        { "D12h", "the lambda's parameter 'rest' is a parameter array" },
        { "D12d", "two parameters are named 'x'" },
        { "D12i", "the parameter 'r' is in, and the node set declares a by-reference parameter as ref or out only" },
        { "D12j", "the by-reference parameter 'r' has a default" },
        { "D12k", "the by-reference parameter 'rest' is a parameter array" },
        { "D12l", "the lambda's parameter 'x' is by reference" },
        { "D13", "constant 'K' of decimal is no non-null" },
        { "D13b", "constant 'K' of object is no non-null" },
        { "D14", "names C.N, which is less accessible than the member" },
        { "D14b", "names I, which is less accessible than the member" },
        { "D15", "is no runtime type" },
        { "D15b", "takes 1 positional argument(s), 0 given" },
        { "D15c", "an argument of decimal is no attribute argument type" },
        { "D15d", "an array argument of decimal elements is no attribute argument type" },
        { "D15e", "an element of an array argument is no constant" },
        { "D15f", "an argument is a Load, neither a constant nor a one-dimensional array of constants" },
        { "D15g", "the lambda's parameter 'x' carries an attribute" },
        { "D15h", "an element of an array argument of string elements is int" },
        { "D15i", "positional argument 0 of System.Runtime:System.ObsoleteAttribute is string[], the parameter string" },
        { "D15j", "an argument of decimal is no attribute argument type" },
        { "D15k", "an argument of decimal is no attribute argument type" },
        { "D16", "implements System.IDisposable.Dispose explicitly but neither lists" },
        { "D17", "implements neither System.IDisposable.Dispose" },
        { "D18", "the initializer of field 'f' is string, expected int" },
        { "D19", "a constructor stands in a static class" },
        { "D19b", "a record struct's constructor is public of 1 parameter(s): the node set gives a record struct only a public one of none" },
        { "D19d", "a record struct's constructor is private of 0 parameter(s)" },
        { "D5c", "instance property 'P' in a static class" },
        { "D6d", "method 'set_P' has the name of a property's accessor" },
        { "D8b", "a record struct declares 'ToString', a member its compiler synthesizes" },
        { "D9c", "D9: the record struct contains itself through its instance fields" },
        { "D20", "the static method 'Show' is readonly" },
        { "D20b", "the readonly method 'Show' is a member of a type that is no record struct" },
        { "D20c", "the readonly method 'Show' stores to the instance field 'n' through this" },
        { "D20d", "the readonly method 'Show' calls the setter set_P through this" },
        { "D20e", "the readonly method 'Show' calls the instance method Bump through this, which is not readonly" },
        { "D20f", "the readonly method 'Show' takes the address of the instance field 'n' through this" },
        { "D21", "the abstract method 'M' stands in a type that is no interface" },
        { "D21b", "the interface's method 'M' is not abstract" },
        { "D21c", "the interface declares the instance field 'n'" },
        { "D21d", "the type lists C, which is no interface" },
        { "D21e", "the class interface extends this:J, and the class that has both lists them" },
        { "D21f", "the method 'M' hides an inherited one in a type that is no interface" },
        { "D21g", "the interface's method 'M' is private" },
        { "D21h", "the abstract method 'M' has a body" },
        { "D21j", "the interface declares a constructor" },
        { "D22", "the RecordStruct R states a base type" },
        { "D22b", "the base type this:Base is sealed" },
        { "D22c", "the type derives from itself through this:B" },
        { "D22d", "the type implements neither I.M nor lists it explicitly" },
        { "D22e", "the base type int is no class" },
        { "D20g", "the readonly method 'Show' stores to the instance field 'n' through this" },
        { "D20h", "the readonly method 'Show' stores to this itself through this" },
        { "D20i", "the readonly method 'Show' takes the address of this itself through this" },
        { "B1l", "declares no method set_P(long):void" },
        { "D19c", "two constructors of the type take (int)" },
        { "B1", "declares no field 'nope'" },
        { "B1b", "readonly field 'count' is written" },
        { "B1c", "constant 'K' is read through a field reference" },
        { "B1d", "declares no method Go(int):void" },
        { "B1e", "has no constructor ()" },
        { "B1f", "property 'P' is declared get-only" },
        { "B1g", "field 'count' is declared int, referenced as static int" },
        { "B1h", "has no constructor ()" },
        { "B1i", "has no constructor (long)" },
        { "B1k", "declares no static method Bump(int):void" },
        { "B1j", "readonly field 'count' is written outside a constructor" },
        { "B2", "an implicit conversion to long stands where C# would not apply it" },
        { "B2b", "an implicit conversion to double stands where C# would not apply it" },
        { "B2c", "an implicit conversion to long stands where C# would not apply it" },
        { "B2d", "names the explicit operator 'op_Explicit'" },
        { "B3", "the params elements of 'Sum' are long, the parameter's are int" },
        { "B3b", "which has no params element type" },
        { "B4", "the lambda's returned value is int, its delegate returns long" },
        { "B4b", "the lambda's parameters (int) are not its delegate's ()" },
        { "B4c", "the lambda's returned value is int, its delegate returns bool" },
        { "B5", "does not fit its delegate's" },
        { "B5b", "is an instance method" },
        { "B5c", "is no runtime delegate" },
        { "B5d", "is a static method bound to a receiver" },
        { "B5e", "not of a module type" },
        { "B6", "the catch type string is no class derived from Exception" },
        { "B6b", "Prog is no class derived from Exception" },
        { "B6c", "is unreachable: an earlier catch of System.Exception with no filter catches it first" },
        { "B6d", "a rethrow outside a catch" },
        { "B6e", "a rethrow stands in a finally" },
        { "B6f", "a try with neither a catch nor a finally" },
        { "B7", "a switch section has no case value" },
        { "B7b", "case 1 appears in two sections of a switch" },
        { "B7c", "a switch section has no case value" },
        { "B7d", "case \"F\" appears in two sections of a string switch" },
        { "B7e", "a case guard is int, not a bool" },
        { "B7f", "a case guard is a constant" },
        { "B7g", "a string switch's case is int, not a string" },
        { "B7h", "a case guard is a constant" },
        { "B7i", "a case guard is a constant" },
        { "B7j", "a case guard is a constant" },
        { "B7k", "a string switch's value is the null literal" },
        { "B10", "a span element" },
        { "B11", "Load stands as an expression statement" },
        { "B11b", "Binary stands as a for's step" },
        { "B11c", "Call stands as an expression statement" },
        { "B9", "a null test of a value of type int, which is no reference" },
        { "B9b", "a null test of the null literal" },
        { "B9c", "a null test of a lambda, which is no value" },
        { "B9d", "a null test of a methodgroup, which is no value" },
        { "B9e", "a null test of a value of type this:Prog.Rec, which is no reference" },
        { "B8", "two labels of this body are named 'next'" },
        { "B8b", "the label name 'a b' is no C# identifier" },
        { "B12", "a by-reference return returns the local 'x', which ends with the call" },
        { "B12b", "the field 'n' of a value of this:R ends with the call" },
        { "B12c", "a by-reference return returns a Load, which is no ref of a place" },
        { "B13", "a type pattern tests a value of type int, which is no reference" },
        { "B13b", "a type pattern tests for the type int, which is no reference type" },
        { "B13c", "a type pattern tests for the type this:Prog.Rec, which is no reference type" },
        { "B14", "B14: the temporary that holds a value is loaded" },
        { "B14b", "B14: the temporary that holds a value is taken by Ref" },
        { "B14c", "B14: a value is stored to the temporary that holds a value" },
        { "B15", "B15: the local function 'f' is declared in no enclosing block" },
        { "B15b", "B15: the local function 'f' is called where the local 'x' it reads is not definitely assigned" },
        { "B15c", "B15: two local functions of one block are named 'f'" },
        { "B15d", "B15: the local function 'f' uses the local 'x', which no enclosing block declares before it" },
        { "B15e", "B15: the local function 'g' is called where the local 'x' it reads is not definitely assigned" },
        { "B16", "B16: a var pattern has no designation to capture its subject" },
        { "B16b", "B16: a var pattern stands other than as the whole pattern of a designated pattern test" },
        { "B20", "B20: argument 1 of 'WriteLine' is omitted, and its parameter declares no default" },
        { "B20b", "B20: the omitted argument 2 of 'Opt' states int, the parameter is string" },
        { "B20c", "B20: an omitted argument stands only as an argument of a call whose parameter declares a default" },
        { "B21", "B21: the captured parameter 3 does not exist (the body has 1)" },
        { "B21b", "B21: the captured parameter 0 is named 'x', not 'y'" },
        { "B21c", "B21: the parameter 'x' is read where closure environment" },
        { "B22", "B22: the local 'x' is declared in the declaration space of the local 'x' (C# CS0128)" },
        { "B22b", "B22: the local 'x' is declared in the scope of the local 'x', which an enclosing declaration space of the same function declares (C# CS0136)" },
        { "B22c", "B22: the local 'x' is declared in a declaration space that encloses the local 'x', declared before it in a nested one of the same function (C# CS0136)" },
        { "B22d", "B22: the captured variable 'x' is named where the parameter 'x' of a nested function is in scope" },
        { "B22e", "B22: the local 't' is declared in the declaration space of the local 't' (C# CS0128)" },
        { "B23", "B23: the receiver of 'ToUpperInvariant' is the address of a" },
        { "B24", "B24: a character area is loaded as a value" },
        { "B25", "B25: the instance method StoreWindow is called on the in parameter 'area', and is not readonly" },
        { "B26", "B26: the count of ShiftLeft is no constant from 0 to the width of int less one" },
        { "B22f", "B22: the local 'n' is declared in the scope of the parameter 'n'" },
        { "B17", "B17: the base call names 'M' of this:Other, which is no base class of Derived" },
        { "B17b", "B17: the base call of 'M' has a receiver other than this" },
        { "B17c", "B17: the base call of 'M' stands in a lambda" },
        { "B18", "B18: typeof names string?" },
        { "B19", "B19: the enclosing method's parameter 'n' is named outside the body of a local function" },
        { "B19b", "B19: the enclosing method's parameter 'n' is passed by reference, which no local function captures" },
        { "B19c", "B19: the enclosing method's parameter 0 is named 'n', not 'm'" },
        { "D23", "D23: the virtual slot 'M' stands in a RecordStruct" },
        { "D23b", "D23: the override 'M' names no overridden method" },
        { "D23c", "which is no base class of C" },
        { "D23d", "which is no virtual method that may be overridden (CS0506, CS0239)" },
        { "D23e", "D23: the override 'M' is protected, and the method it overrides public (CS0507)" },
        { "D23f", "D23: the new virtual slot 'M' stands in a sealed class (CS0549)" },
        { "D23g", "D23: a member of the RecordStruct R is protected (CS0666)" },
        { "D23h", "states no base call" },
        { "D23i", "has no accessible parameterless one for the implicit constructor to call (CS1729)" },
        { "D23j", "which converts to int by no implicit reference conversion (CS0508)" },
        { "D23k", "D23: the virtual slot 'M' is private (CS0621)" },
        { "D24", "D24: an interface declares a type initializer" },
        { "D24b", "D24: the type declares 2 type initializers (CS0111)" },
    };

    private static EmitModule Planted(string rule) => rule switch
    {
        "D1" => Module(b => [TypeOf(b, "A"), TypeOf(b, "A")]),
        "D2" => Module(b => [TypeOf(b, "C", visibility: Visibility.Private)]),
        "D3" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "class", Int)])]),
        "D3b" => Module(b => [TypeOf(b, "a b")]),
        "D3c" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "1p", Int)])])]),
        "D4" => Module(b => [TypeOf(b, "C", interfaces: [Disposable, Disposable])]),
        "D4b" => Module(b => [TypeOf(b, "C", interfaces: [Equatable])]),
        "D4c" => Module(b => [TypeOf(b, "C", TypeDeclKind.StaticClass, interfaces: [Disposable])]),
        "D5" => Module(b => [TypeOf(b, "C", TypeDeclKind.StaticClass, methods: [MethodOf(b, "Run")])]),
        "D5b" => Module(b => [TypeOf(b, "C", TypeDeclKind.StaticClass, properties: [Property(b, "P", Int, isStatic: false)])]),
        "D6" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "Run", Int)], methods: [MethodOf(b, "Run")])]),
        "D6b" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "C", Int)])]),
        "D6c" => Module(b => [TypeOf(b, "C", properties: [Property(b, "P", Int)], methods: [MethodOf(b, "get_P", Int)])]),
        "D7" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "a", Int)]), MethodOf(b, "Run", Long, parameters: [ParamOf(b, "b", Int)])])]),
        "D8" => Module(b => [TypeOf(b, "R", TypeDeclKind.RecordStruct, methods: [MethodOf(b, "ToString", Str)])]),
        "D9" => Module(b => [TypeOf(b, "S", TypeDeclKind.RecordStruct, fields: [FieldOf(b, "t", M("T"))]), TypeOf(b, "T", TypeDeclKind.RecordStruct, fields: [FieldOf(b, "s", M("S"))])]),
        "D9b" => Module(b => [TypeOf(b, "S", TypeDeclKind.RecordStruct, fields: [FieldOf(b, "n", new GenericInstance(NullableT, [M("S")]))])]),
        "D10" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "v", VoidT)])]),
        "D10b" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "r", new ByRefType(Int, EmitRefKind.Ref))])])]),
        "D10c" => Module(b => [TypeOf(b, "U", TypeDeclKind.StaticClass), TypeOf(b, "C", fields: [FieldOf(b, "u", M("U"))])]),
        "D10d" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", new GenericParameter(0, GenericOwner.Method))])]),
        "D10e" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "n", NullableT)])]),
        "D11" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "n", Int, nullability: Nullability.Nullable)])]),
        "D12" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "a", Int), ParamOf(b, "a", Int)])])]),
        "D12b" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "a", Int, b.Constant(Long, 1L))])])]),
        "D12c" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "a", Int, b.Constant(Int, 1)), ParamOf(b, "c", Int)])])]),
        "D12d" => Wrap(b => b.Block(b.Do(b.Lambda(null, [ParamOf(b, "x", Int), ParamOf(b, "x", Int)], b.Block(), FuncOfInt, isStatic: true)))),
        // D12's by-reference parameter (kb/Work PB6912): ref only (an out parameter's assignment on every return is not held), with no default (CS1741) and no parameter
        // array (CS1611), never a lambda's (its delegate's Invoke states its parameters)
        "D12i" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [RefOf(b, "r", Int, EmitRefKind.In)])])]),
        "D12j" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [RefOf(b, "r", Int, defaultValue: b.Constant(Int, 0))])])]),
        "D12k" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [RefOf(b, "rest", new ArrayType(Long), isParams: true)])])]),
        "D12l" => Wrap(b => b.Block(b.Do(b.Lambda(null, [RefOf(b, "x", Int)], b.Block(b.Return(b.Constant(Long, 1L))), FuncOfIntToLong, isStatic: true)))),
        "D13" => Module(b => [TypeOf(b, "C", constants: [b.Stamp(new ConstDecl("K", Visibility.Public, b.Constant(DecimalT, 1m)))])]),
        "D13b" => Module(b => [TypeOf(b, "C", constants: [b.Stamp(new ConstDecl("K", Visibility.Public, b.Constant(Obj, null)))])]),
        "D14" => Module(b => [TypeOf(b, "C", nested: [TypeOf(b, "N", visibility: Visibility.Private)], fields: [FieldOf(b, "f", M("C.N"))])]),
        "D14b" => Module(b => [TypeOf(b, "I", visibility: Visibility.Internal), TypeOf(b, "C", methods: [MethodOf(b, "Get", M("I"))])]),
        "D15" => Module(b => [TypeOf(b, "A"), TypeOf(b, "C", attributes: [Attribute(b, M("A"), [])])]),
        "D15b" => Module(b => [TypeOf(b, "C", attributes: [Attribute(b, Obsolete, [Str])])]),
        "D15c" => Module(b => [TypeOf(b, "C", attributes: [Attribute(b, Obsolete, [DecimalT], b.Constant(DecimalT, 1m))])]),
        // D15's array arguments (kb/Work PB6912, ECMA-335 II.23.3: an SZARRAY of elems): of an attribute argument type, every element a constant of it; any other expression is refused;
        // an attribute on a parameter or a return value is held as one on a type, and none stands on a lambda's parameter
        "D15d" => Module(b => [TypeOf(b, "C", attributes: [Attribute(b, Obsolete, [new ArrayType(DecimalT)], b.ArrayInit(DecimalT, b.Constant(DecimalT, 1m)))])]),
        "D15e" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "s", Str, isStatic: true)],
            attributes: [Attribute(b, Obsolete, [new ArrayType(Str)], b.ArrayInit(Str, b.Concat(b.Constant(Str, "a"), b.Load(b.FieldAt(null, new FieldRef(M("C"), "s", Str, true))))))])]),
        "D15f" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "s", Str, isStatic: true)],
            attributes: [Attribute(b, Obsolete, [Str], b.Load(b.FieldAt(null, new FieldRef(M("C"), "s", Str, true))))])]),
        "D15g" => Wrap(b => b.Block(b.Do(b.Lambda(null, [ParamOf(b, "x", Int) with { Attributes = [Attribute(b, Obsolete, [])] }], b.Block(b.Return(b.Constant(Long, 1L))), FuncOfIntToLong, isStatic: true)))),
        "D15h" => Module(b => [TypeOf(b, "C", attributes: [Attribute(b, Obsolete, [new ArrayType(Str)], b.ArrayInit(Str, b.Constant(Int, 1)))])]),
        "D15i" => Module(b => [TypeOf(b, "C", attributes: [Attribute(b, Obsolete, [Str], b.ArrayInit(Str, b.Constant(Str, "a")))])]),
        "D15j" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "a", Int) with { Attributes = [Attribute(b, Obsolete, [DecimalT], b.Constant(DecimalT, 1m))] }])])]),
        "D15k" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", Int) with { ReturnAttributes = [Attribute(b, Obsolete, [DecimalT], b.Constant(DecimalT, 1m))] }])]),
        "D16" => Module(b => [TypeOf(b, "C", methods: [b.Stamp(new MethodDecl("Dispose", [], VoidT, Nullability.Oblivious, false, Visibility.Private, b.Block(), [], Disposable))])]),
        "D17" => Module(b => [TypeOf(b, "C", interfaces: [Disposable])]),
        "D18" => Module(b => [TypeOf(b, "C", fields: [b.Stamp(new FieldDecl("f", Int, Nullability.Oblivious, false, false, Visibility.Public, [], b.Constant(Str, "x")))])]),
        "D19" => Module(b => [TypeOf(b, "C", TypeDeclKind.StaticClass, constructors: [Ctor(b)])]),
        "D19b" => Module(b => [TypeOf(b, "R", TypeDeclKind.RecordStruct, constructors: [Ctor(b, ParamOf(b, "a", Int))])]),
        // the published record's shapes (kb/Work PB6912 step 3): a record struct's one constructor is public and parameterless (CS8958), an auto-implemented property's
        // accessors are names of the type (CS0082) and its backing field part of the layout (CS0523), a readonly method is a record struct's instance method that writes
        // nothing through this (CS0106, CS1604)
        "D19d" => Module(b => [TypeOf(b, "R", TypeDeclKind.RecordStruct, constructors: [b.Stamp(new ConstructorDecl([], Visibility.Private, b.Block()))])]),
        "D5c" => Module(b => [RecordOf(b, "C", TypeDeclKind.StaticClass, Auto(b, "P", Int))]),
        // an interface states a contract (kb/Work PB7251 wave C1): abstract slots only, no instance state, extending interfaces only
        "D21" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "M") with { Slot = MethodSlot.Abstract }])]),
        "D21b" => Module(b => [TypeOf(b, "I", TypeDeclKind.Interface, methods: [MethodOf(b, "M")])]),
        "D21c" => Module(b => [TypeOf(b, "I", TypeDeclKind.Interface, fields: [FieldOf(b, "n", Int)])]),
        "D21d" => Module(b => [TypeOf(b, "C"), TypeOf(b, "D", interfaces: [M("C")])]),
        "D21e" => Module(b => [TypeOf(b, "J", TypeDeclKind.Interface), TypeOf(b, "C"), TypeOf(b, "I", TypeDeclKind.Interface, interfaces: [M("J")])
            with { Attributes = [b.Stamp(new AttributeUse(RuntimeRefs.ConformsToAttribute_1.New.On(M("C")), [], []))] }]),
        "D21f" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "M") with { HidesInherited = true }])]),
        "D21g" => Module(b => [TypeOf(b, "I", TypeDeclKind.Interface, methods: [MethodOf(b, "M", visibility: Visibility.Private) with { Slot = MethodSlot.Abstract }])]),
        "D21h" => Module(b => [TypeOf(b, "I", TypeDeclKind.Interface, methods: [MethodOf(b, "M", body: b.Block(b.Return())) with { Slot = MethodSlot.Abstract }])]),
        "D22" => Module(b => [TypeOf(b, "R", TypeDeclKind.RecordStruct) with { BaseType = Str }]),
        "D22b" => Module(b => [TypeOf(b, "Base"), TypeOf(b, "C", TypeDeclKind.Class) with { BaseType = M("Base") }]),
        "D22c" => Module(b => [TypeOf(b, "A", TypeDeclKind.Class) with { BaseType = M("B") }, TypeOf(b, "B", TypeDeclKind.Class) with { BaseType = M("A") }]),
        "D22d" => Module(b => [TypeOf(b, "I", TypeDeclKind.Interface, methods: [MethodOf(b, "M") with { Slot = MethodSlot.Abstract }]), TypeOf(b, "C", interfaces: [M("I")])]),
        "D22e" => Module(b => [TypeOf(b, "C", TypeDeclKind.Class) with { BaseType = Int }]),
        "D21j" => Module(b => [TypeOf(b, "I", TypeDeclKind.Interface, constructors: [Ctor(b)])]),
        "D6d" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, Auto(b, "P", Int), MethodOf(b, "set_P", parameters: [ParamOf(b, "v", Int)]))]),
        "D8b" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, Auto(b, "ToString", Str))]),
        "D9c" => Module(b => [RecordOf(b, "S", TypeDeclKind.RecordStruct, Auto(b, "Next", M("S")))]),
        "D20" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, MethodOf(b, "Show", isStatic: true) with { IsReadOnly = true })]),
        "D20b" => Module(b => [RecordOf(b, "C", TypeDeclKind.SealedClass, MethodOf(b, "Show") with { IsReadOnly = true })]),
        "D20c" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, FieldOf(b, "n", Int), MethodOf(b, "Show", body: b.Block(
            b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(M("R"))), new FieldRef(M("R"), "n", Int, false)), K(b, 1))))) with { IsReadOnly = true })]),
        "D20d" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, Auto(b, "P", Int), MethodOf(b, "Show", body: b.Block(
            b.Do(b.Call(SetP(M("R")), b.Load(b.ThisAt(M("R"))), K(b, 1))))) with { IsReadOnly = true })]),
        "D20e" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, MethodOf(b, "Bump"), MethodOf(b, "Show", body: b.Block(
            b.Do(b.Call(new MethodRef(M("R"), "Bump", [], VoidT, false, 0), b.Load(b.ThisAt(M("R"))))))) with { IsReadOnly = true })]),
        "D20f" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, FieldOf(b, "n", Int), MethodOf(b, "Bump", isStatic: true, parameters: [RefOf(b, "r", Int)]),
            MethodOf(b, "Show", body: b.Block(b.Do(b.Call(new MethodRef(M("R"), "Bump", [new ByRefType(Int, EmitRefKind.Ref)], VoidT, true, 0), null,
                b.AddressOf(b.FieldAt(b.Load(b.ThisAt(M("R"))), new FieldRef(M("R"), "n", Int, false))))))) with { IsReadOnly = true })]),
        // a field of a value-typed field is this's own storage (this.s.n), and so is this itself, stored or passed by ref
        "D20g" => Module(b => [RecordOf(b, "S", TypeDeclKind.RecordStruct, FieldOf(b, "n", Int)), RecordOf(b, "R", TypeDeclKind.RecordStruct, FieldOf(b, "s", M("S")), MethodOf(b, "Show", body: b.Block(
            b.Do(b.Store(b.FieldAt(b.Load(b.FieldAt(b.Load(b.ThisAt(M("R"))), new FieldRef(M("R"), "s", M("S"), false))), new FieldRef(M("S"), "n", Int, false)), K(b, 1))))) with { IsReadOnly = true })]),
        "D20h" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, FieldOf(b, "n", Int), MethodOf(b, "Show", body: b.Block(
            b.Do(b.Store(b.ThisAt(M("R")), b.Default(M("R")))))) with { IsReadOnly = true })]),
        "D20i" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, FieldOf(b, "n", Int), MethodOf(b, "Bump", isStatic: true, parameters: [RefOf(b, "r", M("R"))]),
            MethodOf(b, "Show", body: b.Block(b.Do(b.Call(new MethodRef(M("R"), "Bump", [new ByRefType(M("R"), EmitRefKind.Ref)], VoidT, true, 0), null,
                b.AddressOf(b.ThisAt(M("R"))))))) with { IsReadOnly = true })]),
        // an auto-implemented property's setter takes its type (kb/Work PB6912)
        "B1l" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, Auto(b, "P", Int), MethodOf(b, "Run", isStatic: true, parameters: [ParamOf(b, "r", M("R"))], body: b.Block(
            b.Do(b.Call(new MethodRef(M("R"), "set_P", [Long], VoidT, false, 0, MethodRole.Setter, [], false), b.Load(b.ParamAt(0, "r", M("R"))), b.Constant(Long, 1L))))))]),
        "D19c" => Module(b => [TypeOf(b, "C", constructors: [Ctor(b, ParamOf(b, "a", Int)), Ctor(b, ParamOf(b, "b", Int))])]),
        "B1" => Wrap(b => b.Block(Use(b, b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), new FieldRef(Self, "nope", Int, false)))))),
        "B1b" => Wrap(b => b.Block(b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(Self)), new FieldRef(Self, "count", Int, false)), b.Constant(Int, 1)))),
            fields: b => [FieldOf(b, "count", Int, isReadOnly: true)]),
        "B1c" => Module(b => [TypeOf(b, "C", constants: [b.Stamp(new ConstDecl("K", Visibility.Public, b.Constant(Int, 7)))],
            methods: [MethodOf(b, "Run", Int, isStatic: true, body: b.Block(b.Return(b.Load(b.FieldAt(null, new FieldRef(M("C"), "K", Int, true))))))])]),
        "B1d" => Wrap(b => b.Block(b.Do(b.Call(new MethodRef(Self, "Go", [Int], VoidT, false, 0), b.Load(b.ThisAt(Self)), b.Constant(Int, 1))))),
        "B1e" => Module(b => [TypeOf(b, "U", TypeDeclKind.StaticClass),
            TypeOf(b, "C", methods: [MethodOf(b, "Run", isStatic: true, body: b.Block(b.Do(b.New(new CtorRef(M("U"), [])))))])]),
        "B1f" => Module(b => [TypeOf(b, "R", TypeDeclKind.RecordStruct, properties: [Property(b, "P", Int)],
            methods: [MethodOf(b, "Run", M("R"), isStatic: true, body: b.Block(b.Return(b.ObjectInit(b.New(new CtorRef(M("R"), [])),
                b.PropertyInit(new PropertyRef(M("R"), "P", Int, new MethodRef(M("R"), "get_P", [], Int, false, 0), new MethodRef(M("R"), "set_P", [Int], VoidT, false, 0), false), b.Constant(Int, 1))))))])]),
        // a type that declares a constructor has no parameterless one (CS1729), and has only the constructors it declares
        "B1h" => Module(b => [TypeOf(b, "C", constructors: [Ctor(b, ParamOf(b, "a", Int))],
            methods: [MethodOf(b, "Make", M("C"), isStatic: true, body: b.Block(b.Return(b.New(new CtorRef(M("C"), [])))))])]),
        "B1i" => Module(b => [TypeOf(b, "C", constructors: [Ctor(b, ParamOf(b, "a", Int))],
            methods: [MethodOf(b, "Make", M("C"), isStatic: true, body: b.Block(b.Return(b.New(new CtorRef(M("C"), [Long]), b.Constant(Long, 1L)))))])]),
        // a constructor stores its type's readonly field through this only: through another instance it may not (CS0191)
        "B1j" => Module(b => [TypeOf(b, "C", fields: [FieldOf(b, "count", Int, isReadOnly: true)],
            constructors: [Ctor(b, [ParamOf(b, "other", M("C"))], b.Block(b.Do(b.Store(b.FieldAt(b.Load(b.ParamAt(0, "other", M("C"))), new FieldRef(M("C"), "count", Int, false)), b.Constant(Int, 1)))))])]),
        "B1g" => Wrap(b => b.Block(Use(b, b.Load(b.FieldAt(null, new FieldRef(Self, "count", Int, true))))), fields: b => [FieldOf(b, "count", Int)]),
        // a call names a by-reference parameter by its by-ref type (kb/Work PB6912): Bump(ref int) is no Bump(int)
        "B1k" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Bump", isStatic: true, parameters: [RefOf(b, "r", Int)]),
            MethodOf(b, "Run", isStatic: true, body: b.Block(b.Do(b.Call(new MethodRef(M("C"), "Bump", [Int], VoidT, true, 0), null, b.Constant(Int, 1)))))])]),
        // B2: (long)x * (long)y with both conversions implicit prints x * y, an int multiply; M((double)i) printed M(i) binds M(int); and a lambda's return, whose
        // target type is the delegate's, which the checker does not hold the value to, is no typed target.
        "B2" => Wrap(b => b.Block(b.Return(b.Binary(BinaryOp.Multiply, b.Convert(K(b, 3), Long, ConversionKind.NumericWiden, isImplicit: true),
            b.Convert(K(b, 4), Long, ConversionKind.NumericWiden, isImplicit: true)))), ret: Long, isStatic: true),
        "B2b" => Wrap(b => b.Block(b.Do(b.Call(new MethodRef(ConsoleT, "WriteLine", [DoubleT], VoidT, true, 0), null,
            b.Convert(K(b, 1), DoubleT, ConversionKind.NumericWiden, isImplicit: true)))), isStatic: true),
        "B2d" => Wrap(b => b.Block(b.Return(b.Convert(b.Load(b.LocalAt(b.NewLocal("x", new PrimitiveType(Primitive.Int128)))), Long, ConversionKind.UserDefined, isImplicit: true,
            userMethod: new MethodRef(new PrimitiveType(Primitive.Int128), "op_Explicit", [new PrimitiveType(Primitive.Int128)], Long, true, 0)))), ret: Long, isStatic: true),
        "B2c" => Wrap(b => b.Block(b.Do(b.Lambda(null, [], b.Block(b.Return(b.Convert(K(b, 1), Long, ConversionKind.NumericWiden, isImplicit: true))), FuncOfLong, isStatic: true))),
            isStatic: true),
        "B3" => Wrap(b => b.Block(b.Do(b.Call(SumParams, null, b.ArrayInit(Long, b.Constant(Long, 1L)))))),
        "D11b" => Wrap(b => b.Block(b.Do(b.Lambda(null, [ParamOf(b, "i", Int)], b.Block(b.Return(b.Constant(Long, 1L))), FuncOfIntToNullableLong, isStatic: true)))),
        "B4" => Wrap(b => b.Block(b.Do(b.Lambda(null, [], b.Block(b.Return(b.Constant(Int, 1))), FuncOfLong, isStatic: true)))),
        "B4b" => Wrap(b => b.Block(b.Do(b.Lambda(null, [ParamOf(b, "x", Int)], b.Block(b.Return(b.Constant(Long, 1L))), FuncOfLong, isStatic: true)))),
        // a delegate outside the Action and Func names answers by its own Invoke: Predicate<int> returns bool
        "B4c" => Wrap(b => b.Block(b.Do(b.Lambda(null, [ParamOf(b, "x", Int)], b.Block(b.Return(b.Constant(Int, 1))), PredicateOfInt, isStatic: true)))),
        // B5 (kb/Work PB6902): a method group binds a static method of its delegate's Invoke signature
        "B5" => Wrap(b => b.Block(Use(b, b.MethodGroup(Parse, ActionT))), isStatic: true),
        "B5b" => Wrap(b => b.Block(Use(b, b.MethodGroup(new MethodRef(ConsoleT, "Beep", [], VoidT, false, 0), ActionT))), isStatic: true),
        "B5c" => Wrap(b => b.Block(Use(b, b.MethodGroup(new MethodRef(ConsoleT, "Beep", [], VoidT, true, 0), Int))), isStatic: true),
        // B5 (kb/Work PB6977): a static method binds no receiver, and an instance method group binds one of a module type, the method being that type's own
        "B5d" => Wrap(b => b.Block(Use(b, b.MethodGroup(new MethodRef(ConsoleT, "Beep", [], VoidT, true, 0), ActionT, b.Load(b.ThisAt(Self)))))),
        "B5e" => Wrap(b => b.Block(Use(b, b.MethodGroup(new MethodRef(ConsoleT, "Beep", [], VoidT, false, 0), ActionT, b.Load(b.ThisAt(Self)))))),
        // B6: an exception region C# compiles. A catch names an exception class (CS0155: a string, a module type, which has no base type); no catch
        // follows an unfiltered catch of a base of its type (CS0160); a rethrow stands in a catch body (CS0156) with no finally nearer (CS0724); a try has a handler (CS1524)
        "B6" => Wrap(b => b.Block(b.Try(b.Block(), [b.Catch(Str, null, null, b.Block())]))),
        "B6b" => Wrap(b => b.Block(b.Try(b.Block(), [b.Catch(Self, null, null, b.Block())]))),
        "B6c" => Wrap(b => b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, null, null, b.Block()), b.Catch(InvalidOperation, null, null, b.Block())]))),
        "B6d" => Wrap(b => b.Block(b.Try(b.Block(b.Rethrow()), [b.Catch(ExceptionT, null, null, b.Block())]))),
        "B6e" => Wrap(b => b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, null, null, b.Block(b.Try(b.Block(), [], b.Block(b.Rethrow()))))]))),
        "B6f" => Wrap(b => b.Block(b.Try(b.Block(), [], null))),
        // D12's parameter array (kb/Work PB6906): the last parameter (CS0231), a one-dimensional array (CS0225), with no default (CS1751), never a lambda's (the tree's lambda is
        // a delegate's, whose Invoke signature has no parameter array)
        "D12e" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamsOf(b, "rest", new ArrayType(Long)), ParamOf(b, "a", Int)])])]),
        "D12f" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamsOf(b, "rest", Long)])])]),
        "D12g" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "Run", parameters: [ParamsOf(b, "rest", new ArrayType(Long), b.Constant(Int, 0))])])]),
        "D12h" => Wrap(b => b.Block(b.Do(b.Lambda(null, [ParamsOf(b, "rest", new ArrayType(Long))], b.Block(), ActionOfLongs, isStatic: true)))),
        // B7 (kb/Work PB6906): every switch section is reached by a case value of its own, and no value names two sections (CS0152)
        "B7" => Wrap(b => b.Block(b.Switch(b.Constant(Int, 1), [b.Section([], b.Block())]))),
        "B7b" => Wrap(b => b.Block(b.Switch(b.Constant(Int, 1), [b.Section([1], b.Block()), b.Section([2, 1], b.Block())]))),
        // B7 over a string switch (kb/Work PB6908, the USE file-name tier): a section has a label (CS1513), a constant case is a string (CS0029) named once (CS0152), and a guard
        // is a bool (CS0029) and no constant (`when true` takes every later case: CS8120)
        "B7c" => Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection(ImmutableArray<SwitchCase>.Empty, b.Block())]))),
        "B7d" => Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection(["F"], b.Block()), b.StringSection(["G", "F"], b.Block())]))),
        "B7e" => Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection([b.GuardCase(b.Binary(BinaryOp.Add, b.Constant(Int, 1), b.Constant(Int, 2)))], b.Block())]))),
        "B7f" => Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection([b.GuardCase(b.Constant(Bool, true))], b.Block()), b.StringSection(["F"], b.Block())]))),
        "B7g" => Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection([b.Stamp(new ConstantCase(b.Constant(Int, 1)))], b.Block())]))),
        // B7 over a guard C# folds to a constant (kb/Work PB6908): `true && true`, `1 == 1` and `"a" == "a"` are constant expressions (ECMA-334 clause 12.23), so a later
        // case is unreachable (CS8120); and a switch on the null literal has no type (CS8119)
        "B7h" => GuardedSwitch(b => b.Logical(LogicalOp.AndAlso, b.Constant(Bool, true), b.Constant(Bool, true))),
        "B7i" => GuardedSwitch(b => b.Binary(BinaryOp.Equal, K(b, 1), K(b, 1))),
        "B7j" => GuardedSwitch(b => b.Call(RuntimeRefs.String.op_Equality, null, b.Constant(Str, "a"), b.Constant(Str, "a"))),
        "B7k" => Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, null), [b.StringSection(["F"], b.Block())]))),
        // B9 (kb/Work PB6908): a null test's operand is a reference (CS0037: an int is never null, nor a record struct), and a value: not the null literal (CS8117), no
        // lambda or method group (CS0837)
        // B11: C# admits as a statement, and as a for's step, only an assignment, a call, an increment or decrement, an await or an object creation (CS0201)
        "B11" => Wrap(b => b.Block(b.Do(b.Load(b.FieldAt(b.Load(b.ThisAt(Self)), new FieldRef(Self, "count", Int, false))))), fields: b => [FieldOf(b, "count", Int)]),
        "B11b" => Wrap(b =>
        {
            var i = b.NewLocal("i", Int);
            return b.Block(b.For([b.LocalDecl(i, K(b, 0))], b.Binary(BinaryOp.Less, b.Load(b.LocalAt(i)), K(b, 3)), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(i)), K(b, 1)), b.Block()));
        }),
        "B11c" => Wrap(b =>
        {
            var e = b.NewLocal("e", ExceptionT);
            return b.Block(b.LocalDecl(e, b.Constant(ExceptionT, null)), b.Do(b.Call(new MethodRef(ExceptionT, "get_Message", [], Str, false, 0, MethodRole.Getter, [], false), b.Load(b.LocalAt(e)))));
        }),
        // B10 (kb/Work PB6912): a span of constants holds constants of its element type (CS0029: a string in a ReadOnlySpan<int>); a span of computed values or of another element type is the intrinsic functions' variadic list, which the checker admits
        "B10" => Wrap(b => b.Block(b.Do(b.Call(RuntimeRefs.VarGroupRunCodec.RunOf, null, b.Constant(Str, ""), b.SpanInit(Int, b.Constant(Str, "a")), b.SpanInit(Int))))),
        "B9" => Wrap(b => b.Block(b.Return(b.IsNull(b.Constant(Int, 1)))), ret: Bool),
        "B9b" => Wrap(b => b.Block(b.Return(b.IsNull(b.Constant(Str, null)))), ret: Bool),
        "B9c" => Wrap(b => b.Block(b.Return(b.IsNull(b.Lambda(null, [], b.Block(b.Return(K(b, 1))), FuncOfInt, isStatic: true)))), ret: Bool),
        "B9d" => Wrap(b => b.Block(b.Return(b.IsNull(b.MethodGroup(new MethodRef(ConsoleT, "Beep", [], VoidT, true, 0), ActionT)))), ret: Bool),
        "B9e" => Wrap(b => b.Block(b.Return(b.IsNull(b.Load(b.ParamAt(0, "r", M("Prog.Rec")))))), ret: Bool, parameters: [new ParameterDecl("r", M("Prog.Rec"), Nullability.Oblivious, null) { Origin = EmitFamily.Display }],
            extraTypes: b => [TypeOf(b, "Rec", TypeDeclKind.RecordStruct, Visibility.Public)]),
        // B13 (kb/Work PB6909): a type pattern is the CLI's isinst, an object reference tested for a reference type: never a value (CS8121), and never for a value type or a record
        // struct, which C# would test by unboxing and the node does not state
        "B13" => Wrap(b => b.Block(b.Return(b.IsPattern(b.Constant(Int, 1), b.OrPattern(b.TypePattern(Str), b.TypePattern(Obj))))), ret: Bool),
        "B13b" => Wrap(b => b.Block(b.Return(b.IsPattern(b.Load(b.ParamAt(0, "o", Obj)), b.OrPattern(b.TypePattern(Str), b.TypePattern(Int))))), ret: Bool,
            parameters: [new ParameterDecl("o", Obj, Nullability.Nullable, null) { Origin = EmitFamily.Display }]),
        "B13c" => Wrap(b => b.Block(b.Return(b.IsPattern(b.Load(b.ParamAt(0, "o", Obj)), b.TypePattern(M("Prog.Rec"))))), ret: Bool,
            parameters: [new ParameterDecl("o", Obj, Nullability.Nullable, null) { Origin = EmitFamily.Display }],
            extraTypes: b => [TypeOf(b, "Rec", TypeDeclKind.RecordStruct, Visibility.Public)]),
        // B8 (kb/Work PB6906): the C# printer writes a label by its name: two labels of one body are two names (CS0140 in one block, CS0158 nested), each an identifier
        "B8" => Wrap(b => b.Block(b.Label(b.NewLabel("next")), b.Block(b.Label(b.NewLabel("next"))))),
        "B8b" => Wrap(b => b.Block(b.Label(b.NewLabel("a b")))),
        "B3b" => Wrap(b => b.Block(b.Do(b.Call(new MethodRef(ConsoleT, "Sum", [Int], VoidT, true, 0, MethodRole.Ordinary, [], true), null, b.ArrayInit(Int, b.Constant(Int, 1)))))),
        // B12 (kb/Work PB6902): a by-reference return hands back a place that outlives the call: never a local (CS8168), a field of a struct's this (CS8170), or a value (CS8150)
        "B12" => Module(b =>
        {
            var x = b.NewLocal("x", Int);
            return [RecordOf(b, "C", TypeDeclKind.SealedClass, Property(b, "P", RefInt, getter: b.Block(b.LocalDecl(x, K(b, 0)), b.Return(b.AddressOf(b.LocalAt(x))))))];
        }),
        "B12b" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, FieldOf(b, "n", Int),
            Property(b, "P", RefInt, getter: b.Block(b.Return(b.AddressOf(b.FieldAt(b.Load(b.ThisAt(M("R"))), new FieldRef(M("R"), "n", Int, false)))))))]),
        "B12c" => Module(b => [RecordOf(b, "C", TypeDeclKind.SealedClass, FieldOf(b, "n", Int),
            Property(b, "P", RefInt, getter: b.Block(b.Return(b.Load(b.FieldAt(b.Load(b.ThisAt(M("C"))), new FieldRef(M("C"), "n", Int, false)))))))]),
        // B14 (kb/Work PB6907): the temporary that holds a value has one use, its read-only address as a receiver; a load, a writable address or a store is a defect
        "B14" => Wrap(b => b.Block(b.Return(b.Load(b.ValueAt(K(b, 1))))), ret: Int),
        "B14b" => Wrap(b => b.Block(b.Do(b.Call(new MethodRef(ConsoleT, "Bump", [RefInt], VoidT, true, 0), null, b.AddressOf(b.ValueAt(K(b, 1)), EmitRefKind.Ref))))),
        "B14c" => Wrap(b => b.Block(b.Do(b.Store(b.ValueAt(K(b, 1)), K(b, 2))))),
        // B15 (kb/Work PB6907): a local function is in scope in the block that declares it; its callers owe the definite assignment of what it reads (CS0165), directly or
        // through the local functions it calls; it reads no local declared after it (CS0841)
        // B16 (kb/Work PB7244): a var pattern captures its subject into the pattern test's designation, so it has one, and it is the test's whole pattern
        "B16" => Wrap(b => b.Block(b.Return(b.IsPattern(K(b, 1), b.VarPattern()))), ret: Bool),
        // B17 (kb/Work PB7251 wave D): a base call runs a proper base's instance method on this, in the method's own body
        "B17" => Module(b => [TypeOf(b, "Other", TypeDeclKind.Class, methods: [MethodOf(b, "M") with { Slot = MethodSlot.Virtual }]), TypeOf(b, "Base", TypeDeclKind.Class),
            TypeOf(b, "Derived", methods: [MethodOf(b, "Run", body: b.Block(b.Do(b.BaseCall(M("Derived"), new MethodRef(M("Other"), "M", [], VoidT, false, 0)))))]) with { BaseType = M("Base") }]),
        "B17b" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class, methods: [MethodOf(b, "M") with { Slot = MethodSlot.Virtual }]),
            TypeOf(b, "Derived", methods: [MethodOf(b, "Run", parameters: [ParamOf(b, "other", M("Derived"))], body: b.Block(b.Do(
                new Call(new MethodRef(M("Base"), "M", [], VoidT, false, 0), b.Load(b.ParamAt(0, "other", M("Derived"))), []) { Origin = EmitFamily.ProgramShell, IsBaseCall = true })))]) with { BaseType = M("Base") }]),
        "B17c" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class, methods: [MethodOf(b, "M") with { Slot = MethodSlot.Virtual }]),
            TypeOf(b, "Derived", methods: [MethodOf(b, "Run", body: b.Block(
                b.LocalDecl(b.NewLocal("inner", RuntimeRefs.Types.Action),
                    b.Lambda(null, [], b.Block(b.Do(b.BaseCall(M("Derived"), new MethodRef(M("Base"), "M", [], VoidT, false, 0)))), RuntimeRefs.Types.Action, isStatic: false))))])
                with { BaseType = M("Base") }]),
        // B18: typeof names a type with a runtime type object of its own
        "B18" => Wrap(b => b.Block(b.Return(b.TypeOf(new NullableType(Str)))), ret: RuntimeRefs.Types.Type),
        // B19 (kb/Work PB7251 wave D): a local function's body names its method's by-value parameter by the parameter's own index, name and type; the method names its own as a ParamPlace
        "B19" => Wrap(b => b.Block(b.Return(b.Load(b.EnclosingParamAt(0, "n", Int)))), ret: Int, parameters: [new ParameterDecl("n", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        "B19b" => Wrap(b =>
        {
            var f = b.NewLocalFunction("f", Int);
            return b.Block(b.LocalFunctionDecl(f, [], b.Block(b.Return(b.Load(b.EnclosingParamAt(0, "n", Int))))), b.Return(b.CallLocal(f)));
        }, ret: Int, parameters: [new ParameterDecl("n", Int, Nullability.Oblivious, null, RefKind: EmitRefKind.Ref) { Origin = EmitFamily.Display }]),
        "B19c" => Wrap(b =>
        {
            var f = b.NewLocalFunction("f", Int);
            return b.Block(b.LocalFunctionDecl(f, [], b.Block(b.Return(b.Load(b.EnclosingParamAt(0, "m", Int))))), b.Return(b.CallLocal(f)));
        }, ret: Int, parameters: [new ParameterDecl("n", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        // D23 (kb/Work PB7251 wave D): the class hierarchy's slots, protected access and the base constructor call
        "D23" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, MethodOf(b, "M") with { Slot = MethodSlot.Virtual })]),
        "D23b" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class), TypeOf(b, "C", methods: [MethodOf(b, "M") with { Slot = MethodSlot.Override }]) with { BaseType = M("Base") }]),
        "D23c" => Module(b => [TypeOf(b, "Other", TypeDeclKind.Class, methods: [MethodOf(b, "M") with { Slot = MethodSlot.Virtual }]), TypeOf(b, "Base", TypeDeclKind.Class),
            TypeOf(b, "C", methods: [MethodOf(b, "M") with { Slot = MethodSlot.Override, Overridden = new MethodRef(M("Other"), "M", [], VoidT, false, 0) }]) with { BaseType = M("Base") }]),
        "D23d" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class, methods: [MethodOf(b, "M")]),
            TypeOf(b, "C", methods: [MethodOf(b, "M") with { Slot = MethodSlot.Override, Overridden = new MethodRef(M("Base"), "M", [], VoidT, false, 0) }]) with { BaseType = M("Base") }]),
        "D23e" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class, methods: [MethodOf(b, "M") with { Slot = MethodSlot.Virtual }]),
            TypeOf(b, "C", methods: [MethodOf(b, "M", visibility: Visibility.Protected) with { Slot = MethodSlot.Override, Overridden = new MethodRef(M("Base"), "M", [], VoidT, false, 0) }]) with { BaseType = M("Base") }]),
        "D23f" => Module(b => [TypeOf(b, "C", methods: [MethodOf(b, "M") with { Slot = MethodSlot.Virtual }])]),
        "D23g" => Module(b => [RecordOf(b, "R", TypeDeclKind.RecordStruct, FieldOf(b, "n", Int, visibility: Visibility.Protected))]),
        "D23h" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class), TypeOf(b, "C", constructors: [Ctor(b)]) with { BaseType = M("Base") }]),
        "D23i" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class, constructors: [Ctor(b, ParamOf(b, "n", Int))]), TypeOf(b, "C") with { BaseType = M("Base") }]),
        "D23j" => Module(b => [TypeOf(b, "Base", TypeDeclKind.Class, methods: [MethodOf(b, "M", Int) with { Slot = MethodSlot.Virtual }]),
            TypeOf(b, "C", methods: [MethodOf(b, "M", Long) with { Slot = MethodSlot.Override, Overridden = new MethodRef(M("Base"), "M", [], Int, false, 0) }]) with { BaseType = M("Base") }]),
        "D23k" => Module(b => [TypeOf(b, "C", TypeDeclKind.Class, methods: [MethodOf(b, "M", visibility: Visibility.Private) with { Slot = MethodSlot.Virtual }])]),
        "D24" => Module(b => [TypeOf(b, "I", TypeDeclKind.Interface) with { Members = [b.Stamp(new StaticConstructorDecl(b.Block()))] }]),
        "D24b" => Module(b => [TypeOf(b, "C") with { Members = [b.Stamp(new StaticConstructorDecl(b.Block())), b.Stamp(new StaticConstructorDecl(b.Block()))] }]),
        "B16b" => Wrap(b => b.Block(b.Return(b.IsPattern(K(b, 1), b.AndPattern(b.VarPattern(), b.RelationalPattern(BinaryOp.Greater, K(b, 0)))))), ret: Bool),
        // B20 (kb/Work PB7251): an argument left out passes its parameter's metadata default, so the parameter declares one and the node states its type; it is never a value of its own
        "B20" => Wrap(b => b.Block(b.Do(b.Call(WriteLine, null, b.Omitted(WriteLine, 0))))),
        "B20b" => Wrap(b => b.Block(b.Do(b.Call(OptionalText, null, K(b, 1), new OmittedArgument(Int) { Origin = EmitFamily.Display })))),
        "B20c" => Wrap(b => b.Block(b.Return(b.Omitted(OptionalText, 1))), ret: Str),
        // B21 (kb/Work PB7251): a captured parameter is the body's own parameter, held under its name and type, and inside its environment's scope it is read through the environment
        "B21" => Wrap(b => b.Block(b.DisplayClass(b.NewEnvironment(), [], false, b.Block(), [new CapturedParameter(3, b.NewLocal("x", Int)) { Origin = EmitFamily.Display }])),
            parameters: [new ParameterDecl("x", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        "B21b" => Wrap(b => b.Block(b.DisplayClass(b.NewEnvironment(), [], false, b.Block(), [new CapturedParameter(0, b.NewLocal("y", Int)) { Origin = EmitFamily.Display }])),
            parameters: [new ParameterDecl("x", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        "B21c" => Wrap(b => b.Block(b.DisplayClass(b.NewEnvironment(), [], false, b.Block(b.Return(b.Load(b.ParamAt(0, "x", Int)))),
            [new CapturedParameter(0, b.NewLocal("x", Int)) { Origin = EmitFamily.Display }])), ret: Int,
            parameters: [new ParameterDecl("x", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        // B22: the names of a function's variables (two generated locals of one stem, a fixed name of a construct that nests)
        "B22" => Wrap(b => b.Block(b.LocalDecl(b.NewLocal("x", Int), K(b, 0)), b.LocalDecl(b.NewLocal("x", Int), K(b, 1)))),
        "B22b" => Wrap(b => b.Block(b.LocalDecl(b.NewLocal("x", Int), K(b, 0)), b.Block(b.LocalDecl(b.NewLocal("x", Int), K(b, 1))))),
        "B22c" => Wrap(b => b.Block(b.Block(b.LocalDecl(b.NewLocal("x", Int), K(b, 1))), b.LocalDecl(b.NewLocal("x", Int), K(b, 0)))),
        "B22d" => Wrap(b =>
        {
            // the lambda's own parameter is named x as well: the printed `(int x) => x` would return the parameter, not the captured local
            var x = b.NewLocal("x", Int);
            var own = b.NewLocal("x", Int);
            var lambda = Closures.Lambda(b, [own], [b.Return(b.Load(b.LocalAt(x)))], FuncOfIntToInt, isStatic: false);
            return Closures.Convert(b.Block(b.LocalDecl(x, K(b, 5)), b.Return(lambda)));
        }, ret: FuncOfIntToInt),
        // two statements of one block print among its statements, so their locals share its declaration space
        "B22e" => Wrap(b => b.Block(
            b.Statement(new StatementSpan("prog.cob", 12, 8, 12, 30, 15), b.Block(b.LocalDecl(b.NewLocal("t", Int), K(b, 0)))),
            b.Statement(new StatementSpan("prog.cob", 13, 8, 13, 30, 15), b.Block(b.LocalDecl(b.NewLocal("t", Int), K(b, 1)))))),
        "B22f" => Wrap(b => b.Block(b.LocalDecl(b.NewLocal("n", Int), K(b, 0))), parameters: [new ParameterDecl("n", Int, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        // B24: a copy of an area shares the characters a later store writes in place
        "B24" => Wrap(b => b.Block(b.LocalDecl(b.NewLocal("copy", RuntimeRefs.Types.CharacterArea), b.Load(b.ParamAt(0, "area", RuntimeRefs.Types.CharacterArea)))),
            parameters: [new ParameterDecl("area", RuntimeRefs.Types.CharacterArea, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        // B25: C# would store into a copy of the area, IL into the caller's
        "B25" => Wrap(b => b.Block(b.Do(b.Call(new MethodRef(RuntimeRefs.Types.CharacterArea, "StoreWindow", [Int, Int, Str], new PrimitiveType(Primitive.Void), false, 0),
                b.Load(b.ParamAt(0, "area", RuntimeRefs.Types.CharacterArea)), K(b, 1), K(b, 1), b.Constant(Str, "x")))),
            parameters: [new ParameterDecl("area", RuntimeRefs.Types.CharacterArea, Nullability.Oblivious, null, RefKind: EmitRefKind.In) { Origin = EmitFamily.Display }]),
        "B26" => Wrap(b => b.Block(b.LocalDecl(b.NewLocal("n", Int), b.Binary(BinaryOp.ShiftLeft, K(b, 1), K(b, 32))))),
        // B23: a reference type's member is reached through the reference, never through the address of the variable that holds it
        "B23" => Wrap(b => b.Block(b.Do(b.Call(new MethodRef(Str, "ToUpperInvariant", [], Str, false, 0), b.AddressOf(b.ParamAt(0, "s", Str))))), parameters: [new ParameterDecl("s", Str, Nullability.Oblivious, null) { Origin = EmitFamily.Display }]),
        "B15" => Wrap(b => b.Block(b.Do(b.CallLocal(b.NewLocalFunction("f", Int))))),
        "B15b" => Wrap(b =>
        {
            var x = b.NewLocal("x", Int);
            var f = b.NewLocalFunction("f", Int);
            return b.Block(b.LocalDecl(x), b.Do(b.CallLocal(f)), b.LocalFunctionDecl(f, [], b.Block(b.Return(b.Load(b.LocalAt(x))))));
        }),
        "B15c" => Wrap(b => b.Block(b.LocalFunctionDecl(b.NewLocalFunction("f", Int), [], b.Block(b.Return(K(b, 1)))),
            b.LocalFunctionDecl(b.NewLocalFunction("f", Int), [], b.Block(b.Return(K(b, 2)))))),
        "B15d" => Wrap(b =>
        {
            var x = b.NewLocal("x", Int);
            var f = b.NewLocalFunction("f", Int);
            return b.Block(b.LocalFunctionDecl(f, [], b.Block(b.Return(b.Load(b.LocalAt(x))))), b.LocalDecl(x, K(b, 0)), b.Do(b.CallLocal(f)));
        }),
        "B15e" => Wrap(b =>
        {
            var x = b.NewLocal("x", Int);
            var f = b.NewLocalFunction("f", Int);
            var g = b.NewLocalFunction("g", Int);
            return b.Block(b.LocalDecl(x), b.LocalFunctionDecl(f, [], b.Block(b.Return(b.Load(b.LocalAt(x))))),
                b.LocalFunctionDecl(g, [], b.Block(b.Return(b.CallLocal(f)))), b.Do(b.CallLocal(g)));
        }),
        _ => throw new ArgumentOutOfRangeException(nameof(rule), rule, "no planted defect"),
    };

    /// <summary>A string switch whose first section's one label is the guard <paramref name="guard"/> builds and whose second is <c>case "F":</c>.</summary>
    private static EmitModule GuardedSwitch(Func<EmitBuilder, EmitExpr> guard) =>
        Wrap(b => b.Block(b.StringSwitch(b.Constant(Str, "s"), [b.StringSection([b.GuardCase(guard(b))], b.Block()), b.StringSection(["F"], b.Block())])));

    /// <summary>A parameter array, <c>params</c> in C#.</summary>
    private static ParameterDecl ParamsOf(EmitBuilder b, string name, EmitType type, Constant? defaultValue = null) =>
        b.Stamp(new ParameterDecl(name, type, Nullability.Oblivious, defaultValue, IsParams: true));

    /// <summary>A public constructor of <paramref name="parameters"/> with an empty body.</summary>
    private static ConstructorDecl Ctor(EmitBuilder b, params ParameterDecl[] parameters) => Ctor(b, [.. parameters], b.Block());

    private static ConstructorDecl Ctor(EmitBuilder b, ImmutableArray<ParameterDecl> parameters, Block body) => b.Stamp(new ConstructorDecl(parameters, Visibility.Public, body));

    private static readonly ByRefType RefInt = new(Int, EmitRefKind.Ref);

    /// <summary>B12's sound counterpart (kb/Work PB6902, a contained program's GLOBAL bridges): a by-reference property returns a place that outlives the call: an instance
    /// field of its class, a static field, an array element, and the variable another type's by-reference property returns. The nested class aliases its container's static
    /// field under the field's own name, so the printer must root the container's static at the module's namespace there (a bare name would bind to the alias itself and recurse): the module is
    /// clean, prints that name qualified, and compiles.</summary>
    [Fact]
    public void AByReferenceProperty_OverStorageThatOutlivesTheCall_IsClean_PrintsTheContainersStaticQualified_AndCompiles()
    {
        var prog = M("Prog");
        var inner = M("Prog.Inner");
        var ints = new ArrayType(Int);
        var module = Module(b =>
        [
            TypeOf(b, "Prog",
                fields: [FieldOf(b, "count", Int), FieldOf(b, "total", Int, isStatic: true), FieldOf(b, "items", ints)],
                properties:
                [
                    Property(b, "Count", RefInt, getter: b.Block(b.Return(b.AddressOf(b.FieldAt(b.Load(b.ThisAt(prog)), new FieldRef(prog, "count", Int, false)))))),
                    Property(b, "First", RefInt, getter: b.Block(b.Return(b.AddressOf(b.ElementAt(b.Load(b.FieldAt(b.Load(b.ThisAt(prog)), new FieldRef(prog, "items", ints, false))), K(b, 0)))))),
                ],
                nested:
                [
                    TypeOf(b, "Inner", fields: [FieldOf(b, "outer", prog)],
                        properties:
                        [
                            Property(b, "total", RefInt, getter: b.Block(b.Return(b.AddressOf(b.FieldAt(null, new FieldRef(prog, "total", Int, true)))))),
                            Property(b, "Count", RefInt, getter: b.Block(b.Return(b.AddressOf(b.DerefAt(b.Call(
                                new MethodRef(prog, "get_Count", [], RefInt, false, 0, MethodRole.Getter, [], false), b.Load(b.FieldAt(b.Load(b.ThisAt(inner)), new FieldRef(inner, "outer", prog, false))))))))),
                        ]),
                ]),
        ]);
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Contains("public ref int total", text, StringComparison.Ordinal);
        Assert.Contains("return ref global::Cobol.T.Prog.total;", text, StringComparison.Ordinal);
        Assert.Contains("return ref outer.Count;", text, StringComparison.Ordinal);
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>⛔ A lambda's own parameter read by a lambda nested in it (kb/Work PB7251, rule B21; ECMA-334 §12.21.6.2): the conversion captures it in the outer body's
    /// environment and reads every other parameter as itself, and the scope the outer lambda is made in captures its local and <c>this</c> for both. The checker admits the result and
    /// the C# it prints is the source an author writes, which Roslyn compiles.</summary>
    [Fact]
    public void ClosuresLambda_CapturesAParameterANestedLambdaReads_PrintsAsCSharpRoslynCompiles()
    {
        var self = new ModuleType("Prog");
        var funcOfIntInt = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, Int]);
        var funcOfIntFunc = new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`2", 2)), [Int, funcOfIntInt]);
        DisplayClassDecl? held = null;
        var module = Wrap(b =>
        {
            var bias = b.NewLocal("bias", Int);
            var x = b.NewLocal("x", Int);
            var z = b.NewLocal("z", Int);
            var y = b.NewLocal("y", Int);
            var inner = Closures.Lambda(b, [y], [b.Return(b.Binary(BinaryOp.Add, b.Binary(BinaryOp.Add, b.Load(b.LocalAt(x)), b.Load(b.LocalAt(y))),
                b.Binary(BinaryOp.Add, b.Load(b.LocalAt(bias)), b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, "n", Int, false))))))], funcOfIntInt, isStatic: false);
            // z, the outer lambda's second parameter, is read only by the outer body: it stays the parameter
            var outer = Closures.Lambda(b, [x, z], [b.Do(b.Store(b.LocalAt(x), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(x)), b.Load(b.LocalAt(z))))), b.Return(inner)],
                new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`3", 3)), [Int, Int, funcOfIntInt]), isStatic: false);
            var scope = Closures.Convert(b.Block(b.LocalDecl(bias, K(b, 5)), b.Return(outer)));
            held = (DisplayClassDecl)((Lambda)((Return)((DisplayClassDecl)scope.Statements.Single()).Scope.Statements[1]).Value!).Body.Statements.Single();
            return scope;
        }, ret: new GenericInstance(new RuntimeType(new TypeRef("System.Runtime", "System", "Func`3", 3)), [Int, Int, funcOfIntInt]), fields: b => [FieldOf(b, "n", Int)]);
        Assert.Equal([0], held!.Parameters.Select(p => p.Index));   // x captured; z read as the parameter
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Contains("return (int x, int z) => { x = x + z; return (int y) => (x + y) + (bias + n); };", text, StringComparison.Ordinal);
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>⛔ B22 follows C#: a lambda's variable may have the name of a variable of the function around it (C# 8 lets it shadow) when the lambda does not name the outer
    /// one, as the DYNAMIC table seeds' nested <c>(int __i) =&gt; …</c> do. The tree is clean and the printed C# compiles, and B22d is the case it must refuse.</summary>
    [Fact]
    public void ALambdaVariable_ThatShadowsAnOuterOneItDoesNotName_IsClean_AndCompiles()
    {
        var module = Wrap(b =>
        {
            var x = b.NewLocal("x", Int);
            var own = b.NewLocal("x", Int);
            var lambda = Closures.Lambda(b, [own], [b.Return(b.Load(b.LocalAt(own)))], FuncOfIntToInt, isStatic: true);
            return Closures.Convert(b.Block(b.LocalDecl(x, K(b, 5)), b.Return(lambda)));
        }, ret: FuncOfIntToInt);
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(PrintDeclared(module)));
    }

    /// <summary>⛔ A delegate's <c>Invoke</c> is its own declaration's (rules B4 and B5; <see cref="RuntimeInterfaceMembers.DelegateSignature"/>), never a guess from its name:
    /// <c>Predicate&lt;int&gt;</c> takes an <c>int</c> and returns <c>bool</c>, <c>Comparison&lt;long&gt;</c> takes two <c>long</c>s and returns <c>int</c> (no type argument of its own),
    /// and a type that is no delegate has none. The lambdas of both, made to those signatures, are admitted and print as C# Roslyn compiles.</summary>
    [Fact]
    public void ADelegatesInvoke_IsItsDeclarations_PredicateAndComparisonAmongThem()
    {
        var predicate = RuntimeInterfaceMembers.DelegateSignature(PredicateOfInt)!.Value;
        Assert.Equal(["int"], predicate.Parameters.Select(t => EmitTypeText.Format(t, TypeTextParts.Shape)));
        Assert.Equal("bool", EmitTypeText.Format(predicate.Return));
        var comparison = RuntimeInterfaceMembers.DelegateSignature(ComparisonOfLong)!.Value;
        Assert.Equal(["long", "long"], comparison.Parameters.Select(t => EmitTypeText.Format(t)));
        Assert.Equal("int", EmitTypeText.Format(comparison.Return));
        Assert.Null(RuntimeInterfaceMembers.DelegateSignature(new RuntimeType(new TypeRef("System.Runtime", "System", "String", 0))));

        var module = Wrap(b =>
        {
            var p = b.NewLocal("p", PredicateOfInt);
            var c = b.NewLocal("c", ComparisonOfLong);
            return b.Block(
                b.LocalDecl(p, b.Lambda(null, [ParamOf(b, "x", Int)], b.Block(b.Return(b.Binary(BinaryOp.Greater, b.Load(b.ParamAt(0, "x", Int)), K(b, 3)))), PredicateOfInt, isStatic: true)),
                b.LocalDecl(c, b.Lambda(null, [ParamOf(b, "x", Long), ParamOf(b, "y", Long)], b.Block(b.Return(K(b, 0))), ComparisonOfLong, isStatic: true)));
        });
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(PrintDeclared(module)));
    }

    /// <summary>A local function (kb/Work PB6907) the checker admits prints as C# Roslyn compiles: declared after its call, it reads and writes a local of the enclosing body
    /// assigned before the call, takes a parameter with a default, calls another local function, and the IL emitter refuses the body that holds it.</summary>
    [Fact]
    public void ALocalFunction_ThatCapturesAnAssignedLocal_PrintsAsCSharpRoslynCompiles()
    {
        var module = Wrap(b =>
        {
            var x = b.NewLocal("x", Int);
            var f = b.NewLocalFunction("f", Int);
            var g = b.NewLocalFunction("g", Int);
            return b.Block(
                b.LocalDecl(x, K(b, 1)),
                b.Return(b.CallLocal(g, K(b, 2), b.Constant(Bool, true))),
                b.LocalFunctionDecl(f, [b.Stamp(new ParameterDecl("y", Int, Nullability.Oblivious, null))],
                    b.Block(b.Do(b.Store(b.LocalAt(x), b.Load(b.ParamAt(0, "y", Int)))), b.Return(b.Load(b.LocalAt(x))))),
                b.LocalFunctionDecl(g, [b.Stamp(new ParameterDecl("y", Int, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("d", Bool, Nullability.Oblivious, b.Constant(Bool, false)))],
                    b.Block(b.Return(b.CallLocal(f, b.Load(b.ParamAt(0, "y", Int)))))));
        }, ret: Int);
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Contains("int g(int y, bool d = false)", text, StringComparison.Ordinal);
        Assert.Contains("return g(2, true);", text, StringComparison.Ordinal);
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>A get-only property whose getter returns the default of its type.</summary>
    private static PropertyDecl Property(EmitBuilder b, string name, EmitType type, bool isStatic = false, Visibility visibility = Visibility.Public, Block? getter = null) =>
        b.Stamp(new PropertyDecl(name, type, Nullability.Oblivious, isStatic, visibility, getter ?? b.Block(b.Return(b.Default(type)))));

    private static string IdOf(string rule) => Regex.Match(rule, @"^([DB]\d+)[a-z]?$").Groups[1].Value;

    [Theory]
    [MemberData(nameof(Rules))]
    public void EveryDeclarationRule_IsRedOnItsPlantedDefect(string rule, string fragment)
    {
        var findings = EmitTreeChecker.Check(Planted(rule));
        string id = IdOf(rule) + ":";
        Assert.True(findings.Any(f => f.Message.StartsWith(id, StringComparison.Ordinal) && f.Message.Contains(fragment, StringComparison.Ordinal)),
            $"{rule}: expected a finding '{id} …{fragment}…', got: {string.Join(" | ", findings)}");
    }

    /// <summary>B6 is held to C#: each planted exception-region defect prints as C# that Roslyn refuses with an error the rule table names.</summary>
    [Theory]
    [InlineData("B6", "CS0155")]
    [InlineData("B6b", "CS0155")]
    [InlineData("B6c", "CS0160")]
    [InlineData("B6d", "CS0156")]
    [InlineData("B6e", "CS0724")]
    [InlineData("B6f", "CS1524")]
    public void EachExceptionRegionDefect_IsTheErrorCSharpReports(string rule, string error) =>
        Assert.Contains(error, CSharpErrors(PrintDeclared(Planted(rule))));

    /// <summary>The dispatcher's rules are held to C# (kb/Work PB6906): each planted parameter-array, switch-section and label defect prints as C# that Roslyn refuses with an
    /// error the rule table names.</summary>
    [Theory]
    [InlineData("D12e", "CS0231")]
    [InlineData("D12f", "CS0225")]
    [InlineData("D12g", "CS1751")]
    [InlineData("D12j", "CS1741")]
    [InlineData("D12k", "CS1611")]
    [InlineData("B7", "CS1513")]
    [InlineData("B7b", "CS0152")]
    [InlineData("B7c", "CS1513")]
    [InlineData("B7d", "CS0152")]
    [InlineData("B7e", "CS0029")]
    [InlineData("B7f", "CS8120")]
    [InlineData("B7g", "CS0029")]
    [InlineData("B8", "CS0158")]
    [InlineData("B8b", "CS1002")]
    [InlineData("B7h", "CS8120")]
    [InlineData("B7i", "CS8120")]
    [InlineData("B7j", "CS8120")]
    [InlineData("B7k", "CS8119")]
    [InlineData("B10", "CS0029")]
    [InlineData("B11", "CS0201")]
    [InlineData("B11b", "CS0201")]
    [InlineData("B11c", "CS0201")]
    [InlineData("B9", "CS0037")]
    [InlineData("B9b", "CS8117")]
    [InlineData("B9c", "CS0837")]
    [InlineData("B9d", "CS0837")]
    [InlineData("B9e", "CS0037")]
    [InlineData("D19d", "CS8958")]
    [InlineData("D5c", "CS0708")]
    [InlineData("D6d", "CS0082")]
    [InlineData("D9c", "CS0523")]
    [InlineData("D20", "CS8657")]
    [InlineData("D20b", "CS0106")]
    [InlineData("D20c", "CS1604")]
    [InlineData("D20d", "CS1604")]
    [InlineData("D20f", "CS1605")]
    [InlineData("D20g", "CS1604")]
    [InlineData("D20h", "CS1604")]
    [InlineData("D20i", "CS1605")]
    [InlineData("B1l", "CS0266")]
    [InlineData("B12", "CS8168")]
    [InlineData("B12b", "CS8354")]   // a record struct's instance property prints readonly (CSharpDeclPrinter), so Roslyn reports the readonly member's CS8354 where a mutable one's is CS8170
    [InlineData("B12c", "CS8150")]
    [InlineData("B13", "CS8121")]
    [InlineData("B14b", "CS1510")]
    [InlineData("B14c", "CS0131")]
    [InlineData("B15", "CS0103")]
    [InlineData("B15b", "CS0165")]
    [InlineData("B15c", "CS0128")]
    [InlineData("B15d", "CS0841")]
    [InlineData("B15e", "CS0165")]
    [InlineData("B18", "CS8639")]
    [InlineData("B22", "CS0128")]
    [InlineData("B22b", "CS0136")]
    [InlineData("B22c", "CS0136")]
    [InlineData("B22e", "CS0128")]
    [InlineData("B22f", "CS0136")]
    [InlineData("B19b", "CS1628")]
    [InlineData("B19c", "CS0103")]
    [InlineData("D23b", "CS0115")]
    [InlineData("D23d", "CS0506")]
    [InlineData("D23e", "CS0507")]
    [InlineData("D23f", "CS0549")]
    [InlineData("D23g", "CS0666")]
    [InlineData("D23i", "CS7036")]   // C# reports the implicit constructor's missing argument as CS7036 where an explicit `: base()` would be CS1729
    [InlineData("D23j", "CS0508")]
    [InlineData("D23k", "CS0621")]
    [InlineData("D24b", "CS0111")]
    public void EachDispatcherDefect_IsTheErrorCSharpReports(string rule, string error) =>
        Assert.Contains(error, CSharpErrors(PrintDeclared(Planted(rule))));

    /// <summary>Every rule of the checker's table has its planted defect here, and every planted id is a rule of the table.</summary>
    [Fact]
    public void EveryRuleOfTheTable_HasAPlantedDefect()
    {
        var planted = Rules().Select(r => IdOf((string)r[0])).ToHashSet(StringComparer.Ordinal);
        Assert.Equal(EmitDeclarationChecker.Rules.Select(r => r.Id).Order(StringComparer.Ordinal), planted.Order(StringComparer.Ordinal));
    }

    /// <summary>⛔ THE DRIFT TEST OF THE RULE TABLE (review round 5): every positional property of every declaration node (each concrete <see cref="EmitDecl"/>) has a row in
    /// <c>EmitDeclarationChecker.PropertyRules</c>, naming rules of the table or saying why none is needed; no row names a property that does not exist.</summary>
    [Fact]
    public void EveryDeclarationProperty_HasARuleRowOrANoRuleRow()
    {
        // Every state-bearing property: a primary-constructor parameter, and any public property with a setter or init accessor declared in a record's body,
        // less the inherited Origin and the compiler's EqualityContract. A computed property (PropertyDecl.GetterName) has neither.
        var properties = typeof(EmitDecl).Assembly.GetTypes()
            .Where(t => (t.IsSubclassOf(typeof(EmitDecl)) && !t.IsAbstract) || t == typeof(MethodRef) || t == typeof(CtorRef))   // and the references a call carries (B1, B2)
            .SelectMany(t => t.GetConstructors(BindingFlags.Public | BindingFlags.Instance).MaxBy(c => c.GetParameters().Length)!.GetParameters().Select(p => p.Name!)
                .Concat(t.GetProperties(BindingFlags.Public | BindingFlags.Instance).Where(p => p.SetMethod is not null && p.Name is not ("Origin" or "EqualityContract"))
                    .Select(p => p.Name))
                .Select(name => $"{t.Name}.{name}"))
            .ToHashSet(StringComparer.Ordinal);
        Assert.Contains("TypeDecl.Kind", properties);       // the reflection sees the nodes
        var ids = EmitDeclarationChecker.Rules.Select(r => r.Id).ToHashSet(StringComparer.Ordinal);
        var missing = properties.Where(p => !EmitDeclarationChecker.PropertyRules.ContainsKey(p)).Order(StringComparer.Ordinal).ToList();
        var stale = EmitDeclarationChecker.PropertyRules.Keys.Where(k => !properties.Contains(k)).Order(StringComparer.Ordinal).ToList();
        var bad = EmitDeclarationChecker.PropertyRules.Where(kv => kv.Value.StartsWith("none: ", StringComparison.Ordinal)
                ? kv.Value.Length <= "none: ".Length + 10
                : kv.Value.Split(' ').Any(id => !ids.Contains(id)))
            .Select(kv => $"{kv.Key} = {kv.Value}").ToList();
        Assert.True(missing.Count == 0 && stale.Count == 0 && bad.Count == 0,
            $"declaration properties with no rule row: [{string.Join(", ", missing)}]; rows for no property: [{string.Join(", ", stale)}]; rows naming no rule or no reason: [{string.Join("; ", bad)}]");
        var unused = ids.Where(id => !EmitDeclarationChecker.PropertyRules.Values.Any(v => v.Split(' ').Contains(id))).ToList();
        Assert.True(unused.Count == 0, $"rules no property row names: {string.Join(", ", unused)}");
    }

    /// <summary>The review rounds' probe cases that the narrowed node set can still state are refused by a rule: a private top-level type (round 5 case F, D2), a void
    /// field (M, D10), two parameters of one name (N, D12), a record struct holding itself through a generic instance (H's sibling through a runtime generic, D9b),
    /// a member of a less accessible type (O's sibling, D14). The rest are not statable: see DESIGN-emit-tree.md §6.</summary>
    [Theory]
    [InlineData("D2")]
    [InlineData("D10")]
    [InlineData("D12")]
    [InlineData("D9b")]
    [InlineData("D14")]
    public void TheRoundFiveProbeCasesStillStatable_AreRefused(string rule) => Assert.NotEmpty(EmitTreeChecker.Check(Planted(rule)));

    /// <summary>D3 is the C# identifier grammar, Unicode included: a COBOL word of extended letters keeps a Roman numeral (Nl) and a decomposed accent (Mn),
    /// which C# accepts; a punctuation character, a leading digit or a keyword is no identifier.</summary>
    [Theory]
    [InlineData("CAFÉ", true)]
    [InlineData("XⅫY", true)]
    [InlineData("Ⅻ", true)]
    [InlineData("_A1", true)]
    [InlineData("A‍B", true)]
    [InlineData("X?Y", false)]
    [InlineData("1A", false)]
    [InlineData("́A", false)]
    [InlineData("class", false)]
    [InlineData("", false)]
    public void D3_IsTheCSharpIdentifierGrammar(string name, bool identifier) =>
        Assert.Equal(identifier, EmitDeclarationChecker.IsIdentifier(name));

    /// <summary>A module of the shapes the narrowed set states is clean: a public sealed program class listing a runtime interface and implementing its one
    /// member implicitly (a public <c>Dispose</c>; the explicit form and its rules are InterfaceImplementationRulesTests'), with a constant, static, readonly
    /// and instance fields, a static and an instance method (a defaulted parameter), a get-only property read through its getter, a private nested record struct (named by its simple name, ModuleTypeKeys) used by
    /// a private method and created by <c>new</c>, an attribute; and an internal static class.</summary>
    [Fact]
    public void AModuleThatKeepsEveryRule_IsClean()
    {
        var prog = M("Prog");
        var rec = M("Rec");
        var module = Module(b =>
        [
            TypeOf(b, "Prog", interfaces: [Disposable],
                constants: [b.Stamp(new ConstDecl("N", Visibility.Private, b.Constant(Int, 3)))],
                fields: [FieldOf(b, "count", Int), FieldOf(b, "total", Long, isStatic: true), FieldOf(b, "name", Str, isReadOnly: true, nullability: Nullability.Nullable)],
                properties: [Property(b, "Ready", Bool, isStatic: true, visibility: Visibility.Private, getter: b.Block(b.Return(b.Constant(Bool, true))))],
                methods:
                [
                    MethodOf(b, "Run", Int, parameters: [ParamOf(b, "a", Int), ParamOf(b, "b", Int, b.Constant(Int, 0))], body: b.Block(
                        b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(prog)), new FieldRef(prog, "count", Int, false)), b.Constant(Int, 1))),
                        b.Do(b.Call(new MethodRef(prog, "get_Ready", [], Bool, true, 0), null)),
                        b.Do(b.Call(new MethodRef(prog, "Make", [], rec, true, 0), null)),
                        Use(b, b.MethodGroup(new MethodRef(M("Program"), "Main", [], VoidT, true, 0), ActionT)),   // a static method as an Action (B5, kb/Work PB6902)
                        Use(b, b.MethodGroup(new MethodRef(prog, "Dispose", [], VoidT, false, 0), ActionT, b.Load(b.ThisAt(prog)))),   // an instance method bound to this (B5, kb/Work PB6977)
                        b.Return(b.Load(b.FieldAt(b.Load(b.ThisAt(prog)), new FieldRef(prog, "count", Int, false)))))),
                    MethodOf(b, "Dispose"),
                    MethodOf(b, "Make", rec, isStatic: true, visibility: Visibility.Private, body: b.Block(b.Return(b.New(new CtorRef(rec, []))))),
                    MethodOf(b, "Nest", M("Prog.Inner"), visibility: Visibility.Private, body: b.Block(b.Return(b.New(new CtorRef(M("Prog.Inner"), [prog]), b.Load(b.ThisAt(prog)))))),
                ],
                nested:
                [
                    TypeOf(b, "Rec", TypeDeclKind.RecordStruct, Visibility.Private, fields: [FieldOf(b, "x", Int), FieldOf(b, "items", new ArrayType(rec))]),
                    // a contained class whose constructor stores its readonly field through this (kb/Work PB6902), made by new with its argument
                    TypeOf(b, "Inner", visibility: Visibility.Private, fields: [FieldOf(b, "outer", prog, isReadOnly: true)],
                        constructors: [Ctor(b, [ParamOf(b, "o", prog)], b.Block(b.Do(b.Store(b.FieldAt(b.Load(b.ThisAt(M("Prog.Inner"))), new FieldRef(M("Prog.Inner"), "outer", prog, false)),
                            b.Load(b.ParamAt(0, "o", prog))))))]),
                ],
                attributes: [Attribute(b, Obsolete, [Str], b.Constant(Str, "pilot"))]),
            TypeOf(b, "Program", TypeDeclKind.StaticClass, Visibility.Internal, methods: [MethodOf(b, "Main", isStatic: true, visibility: Visibility.Private)]),
        ]);
        Assert.Empty(EmitTreeChecker.Check(module));
    }
}
