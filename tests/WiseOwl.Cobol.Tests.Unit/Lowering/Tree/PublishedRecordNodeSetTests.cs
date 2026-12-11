// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The declaration shapes the published record struct needs (kb/Work PB6912 step 3; DESIGN-emit-tree.md sections 2 and 6): a record struct's public parameterless constructor,
/// an auto-implemented property read and written through its accessors, a readonly instance method, and an <c>out</c> parameter held to definite assignment. Each shape the
/// checker passes is C# Roslyn compiles, printed as the emitters will write it; the declaration defects are the planted ones of <see cref="EmitDeclarationRulesTests"/>
/// (D5c, D6d, D8b, D9c, D19b, D19d, D20 to D20f, B1l), and the <c>out</c> parameter's flow is held here.
/// </summary>
public sealed class PublishedRecordNodeSetTests
{
    private static readonly ModuleType R = new("R");
    private static readonly MethodRef GetP = new(R, "get_P", [], Str, false, 0, MethodRole.Getter, [], false);
    private static readonly MethodRef SetP = new(R, "set_P", [Str], VoidT, false, 0, MethodRole.Setter, [], false);

    /// <summary><c>public record struct R { public R() { P = ""; } public string P { get; set; } public readonly string Show() =&gt; P;
    /// public static bool TryGet(string s, out R r) { r = new R(); r.P = s; return true; } }</c>.</summary>
    private static EmitModule Shapes()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var ctor = b.Stamp(new ConstructorDecl([], Visibility.Public, b.Block(b.Do(b.Call(SetP, b.Load(b.ThisAt(R)), b.Constant(Str, ""))))));
        var p = b.Stamp(new AutoPropertyDecl("P", Str, Nullability.Oblivious, false, Visibility.Public));
        var show = MethodOf(b, "Show", Str, body: b.Block(b.Return(b.Call(GetP, b.Load(b.ThisAt(R)))))) with { IsReadOnly = true };
        var tryGet = MethodOf(b, "TryGet", Bool, isStatic: true, parameters: [ParamOf(b, "s", Str), OutOf(b, "r", R)], body: b.Block(
            b.Do(b.Store(b.ParamAt(1, "r", R), b.New(new CtorRef(R, [])))),
            b.Do(b.Call(SetP, b.Load(b.ParamAt(1, "r", R)), b.Load(b.ParamAt(0, "s", Str)))),
            b.Return(b.Constant(Bool, true))));
        var record = b.Stamp(new TypeDecl("R", TypeDeclKind.RecordStruct, Visibility.Public, [], [ctor, p, show, tryGet], []));
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [record], [])));
    }

    private static ParameterDecl OutOf(EmitBuilder b, string name, EmitType type) => b.Stamp(new ParameterDecl(name, type, Nullability.Oblivious, null, RefKind: EmitRefKind.Out));

    [Fact]
    public void ThePublishedRecordShapes_AreClean_AndCompile()
    {
        var module = Shapes();
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains("public record struct R", text, StringComparison.Ordinal);
        Assert.Contains("public R()", text, StringComparison.Ordinal);
        Assert.Contains("public string P { get; set; }", text, StringComparison.Ordinal);
        Assert.Contains("public readonly string Show()", text, StringComparison.Ordinal);
        Assert.Contains("public static bool TryGet(string s, out R r)", text, StringComparison.Ordinal);
    }

    /// <summary>An <c>out</c> parameter is unassigned at entry (C# CS0269 where it is read first) and assigned at every return (CS0177), so the checker holds the same.</summary>
    [Theory]
    [InlineData("read", "the out parameter 'r' is read before it is definitely assigned", "CS0269")]
    [InlineData("return", "the out parameter 'r' is not definitely assigned at a return", "CS0177")]
    [InlineData("end", "the out parameter 'r' is not definitely assigned at the end of the body", "CS0177")]
    public void AnOutParameter_IsHeldToDefiniteAssignment_AsCSharpHoldsIt(string defect, string finding, string error)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var store = b.Do(b.Store(b.ParamAt(0, "r", Int), b.Constant(Int, 1)));
        var (returns, statements) = defect switch
        {
            "read" => (Int, ImmutableArray.Create<EmitStmt>(b.Do(b.Call(WriteLine, null, b.Call(new MethodRef(Int, "ToString", [], Str, false, 0), b.Load(b.ParamAt(0, "r", Int))))), store,
                b.Return(b.Constant(Int, 0)))),
            "return" => (Int, ImmutableArray.Create<EmitStmt>(b.If(b.Constant(Bool, true), b.Block(b.Return(b.Constant(Int, 0)))), store, b.Return(b.Constant(Int, 1)))),
            _ => (VoidT, ImmutableArray.Create<EmitStmt>(b.If(b.Constant(Bool, false), b.Block(store)))),
        };
        var method = MethodOf(b, "Get", returns, isStatic: true, parameters: [OutOf(b, "r", Int)], body: b.Block([.. statements]));
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [method])], [])));
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains(finding, StringComparison.Ordinal));
        Assert.Contains(error, CSharpErrors(PrintDeclared(module)));
    }

    /// <summary>The published record's expression shapes (kb/Work PB6912 step 3): <c>for (int i = 0; i &lt; a.Length; i = i + 1) a[i] = s ?? "";</c>, and
    /// <c>return bad is null ? n : throw bad;</c>, clean and compiled.</summary>
    [Fact]
    public void AForLoop_ACoalesce_AndAThrowExpression_AreClean_AndCompile()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var i = b.NewLocal("i", Int);
        var a = new ArrayType(Str);
        var fill = MethodOf(b, "Fill", isStatic: true, parameters: [ParamOf(b, "a", a), ParamOf(b, "s", Str)], body: b.Block(
            b.For([b.LocalDecl(i, b.Constant(Int, 0))], b.Binary(BinaryOp.Less, b.Load(b.LocalAt(i)), b.ArrayLength(b.Load(b.ParamAt(0, "a", a)))),
                b.Store(b.LocalAt(i), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(i)), b.Constant(Int, 1))),
                b.Block(b.Do(b.Store(b.ElementAt(b.Load(b.ParamAt(0, "a", a)), b.Load(b.LocalAt(i))), b.Coalesce(b.Load(b.ParamAt(1, "s", Str)), b.Constant(Str, ""))))))));
        var pick = MethodOf(b, "Pick", Int, isStatic: true, parameters: [ParamOf(b, "bad", ExceptionT), ParamOf(b, "n", Int)], body: b.Block(
            b.Return(b.Conditional(b.IsNull(b.Load(b.ParamAt(0, "bad", ExceptionT))), b.Load(b.ParamAt(1, "n", Int)), b.ThrowExpr(b.Load(b.ParamAt(0, "bad", ExceptionT)), Int)))));
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [fill, pick])], [])));
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains("for (int i = 0; i < a.Length; i = i + 1)", text, StringComparison.Ordinal);
        Assert.Contains("s ?? \"\"", text, StringComparison.Ordinal);
        Assert.Contains(": throw bad;", text, StringComparison.Ordinal);
    }

    /// <summary>A throw expression stands only as an arm of a conditional or the right of <c>??</c> (C# CS8115 elsewhere); the left of <c>??</c> is a reference (C# lifts a value
    /// type's through <c>Nullable&lt;T&gt;</c>, which the node does not state: CS0019); a <c>for</c>'s variable is out of scope after the loop (CS0103); and an array length is an array's (CS1061).</summary>
    [Theory]
    [InlineData("throw", "a throw expression stands where C# admits none", "CS8115")]
    [InlineData("coalesce", "the left of ?? is a value of type int, which is no reference", "CS0019")]
    [InlineData("scope", "local 'i' is used outside the scope that declares it", "CS0103")]
    [InlineData("length", "the length of a value of type int, which is no array", "CS1061")]
    public void TheExpressionShapes_AreHeldToWhereCSharpAdmitsThem(string defect, string finding, string error)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var i = b.NewLocal("i", Int);
        Block body = defect switch
        {
            "throw" => b.Block(b.Return(b.Binary(BinaryOp.Add, b.Constant(Int, 1), b.ThrowExpr(b.New(new CtorRef(ExceptionT, [])), Int)))),
            "coalesce" => b.Block(b.Return(b.Coalesce(b.Constant(Int, 1), b.Constant(Int, 2)))),
            "length" => b.Block(b.Return(b.ArrayLength(b.Constant(Int, 1)))),
            _ => b.Block(b.For([b.LocalDecl(i, b.Constant(Int, 0))], b.Binary(BinaryOp.Less, b.Load(b.LocalAt(i)), b.Constant(Int, 3)),
                b.Store(b.LocalAt(i), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(i)), b.Constant(Int, 1))), b.Block()), b.Return(b.Load(b.LocalAt(i)))),
        };
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [MethodOf(b, "Run", Int, isStatic: true, body: body)])], [])));
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains(finding, StringComparison.Ordinal));
        Assert.Contains(error, CSharpErrors(PrintDeclared(module)));
    }

    private static readonly MethodRef GetMessage = new(ExceptionT, "get_Message", [], Str, false, 0, MethodRole.Getter, [], false);
    private static readonly RuntimeType ArrayT = new(new TypeRef("System.Runtime", "System", "Array", 0));
    private static readonly PropertyRef ArrayLength = new(ArrayT, "Length", Int, new MethodRef(ArrayT, "get_Length", [], Int, false, 0, MethodRole.Getter, [], false), null, false);
    private static readonly PropertyRef StringLength = new(Str, "Length", Int, new MethodRef(Str, "get_Length", [], Int, false, 0, MethodRole.Getter, [], false), null, false);

    /// <summary>The published record's pattern shapes (kb/Work PB6912 step 3): <c>if ((e?.Message) is { Length: 3 } m) return m;</c>, <c>return a is { Length: 1 } w ? w[0] : "";</c>
    /// and <c>if (a is { } t) return t[0];</c>, clean and compiled, each designation read only where its test is true.</summary>
    [Fact]
    public void PatternTests_AndANullConditionalRead_AreClean_AndCompile()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var a = new ArrayType(Str);
        var m = b.NewLocal("m", Str);
        var w = b.NewLocal("w", a);
        var t = b.NewLocal("t", a);
        var message = MethodOf(b, "Message", Str, isStatic: true, parameters: [ParamOf(b, "e", ExceptionT)], body: b.Block(
            b.If(b.IsPattern(b.NullConditionalGet(b.Load(b.ParamAt(0, "e", ExceptionT)), GetMessage), b.PropertyPattern(b.Subpattern(StringLength, b.Stamp(new ConstantPattern(b.Constant(Int, 3))))), m),
                b.Block(b.Return(b.Load(b.LocalAt(m))))),
            b.Return(b.Constant(Str, ""))));
        var first = MethodOf(b, "First", Str, isStatic: true, parameters: [ParamOf(b, "a", a)], body: b.Block(
            b.If(b.IsPattern(b.Load(b.ParamAt(0, "a", a)), b.PropertyPattern(), t), b.Block(b.Return(b.Load(b.ElementAt(b.Load(b.LocalAt(t)), b.Constant(Int, 0)))))),
            b.Return(b.Conditional(b.IsPattern(b.Load(b.ParamAt(0, "a", a)), b.PropertyPattern(b.Subpattern(ArrayLength, b.Stamp(new ConstantPattern(b.Constant(Int, 1))))), w),
                b.Load(b.ElementAt(b.Load(b.LocalAt(w)), b.Constant(Int, 0))), b.Constant(Str, "")))));
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [message, first])], [])));
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains("(e?.Message) is { Length: 3 } m", text, StringComparison.Ordinal);
        Assert.Contains("(a is { Length: 1 } w) ? w[0] : \"\"", text, StringComparison.Ordinal);
        Assert.Contains("a is { } t", text, StringComparison.Ordinal);
    }

    /// <summary>A designation is assigned only where its test is true (C# CS0165 after the if); <c>?.</c> reads a reference-typed property (C# lifts an <c>int</c> to
    /// <c>int?</c>: CS0266 where an <c>int</c> is returned); a property pattern names a property of its subject's type (CS0117).</summary>
    [Theory]
    [InlineData("designation", "local 'w' is read before it is definitely assigned", "CS0165")]
    [InlineData("lifted", "is of a value type int, which C# lifts to Nullable", "CS0266")]
    [InlineData("property", "the property 'Message' of System.Runtime:System.Exception is no property of the subject's type", "CS0117")]
    public void ThePatternShapes_AreHeldToWhatCSharpAdmits(string defect, string finding, string error)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var a = new ArrayType(Str);
        var w = b.NewLocal("w", a);
        var lengthGetter = new MethodRef(Str, "get_Length", [], Int, false, 0, MethodRole.Getter, [], false);
        var (returns, body) = defect switch
        {
            "designation" => (Int, b.Block(b.If(b.IsPattern(b.Load(b.ParamAt(0, "a", a)), b.PropertyPattern(), w), b.Block()), b.Return(b.ArrayLength(b.Load(b.LocalAt(w)))))),
            "lifted" => (Int, b.Block(b.Return(b.NullConditionalGet(b.Load(b.ElementAt(b.Load(b.ParamAt(0, "a", a)), b.Constant(Int, 0))), lengthGetter)))),
            _ => (Bool, b.Block(b.Return(b.IsPattern(b.Load(b.ParamAt(0, "a", a)), b.PropertyPattern(b.Subpattern(new PropertyRef(ExceptionT, "Message", Str, GetMessage, null, false),
                b.Stamp(new ConstantPattern(b.Constant(Str, "x"))))))))),
        };
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [MethodOf(b, "Run", returns, isStatic: true, parameters: [ParamOf(b, "a", a)], body: body)])], [])));
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains(finding, StringComparison.Ordinal));
        Assert.Contains(error, CSharpErrors(PrintDeclared(module)));
    }

    /// <summary>An <c>out</c> argument assigns the caller's variable: a method that passes its own <c>out</c> parameter on as <c>out</c> has assigned it.</summary>
    [Fact]
    public void AnOutParameterPassedOnAsOut_IsAssigned()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Repository);
        var get = new MethodRef(new ModuleType("C"), "Get", [new ByRefType(Int, EmitRefKind.Out)], VoidT, true, 0);
        var inner = MethodOf(b, "Get", isStatic: true, parameters: [OutOf(b, "r", Int)], body: b.Block(b.Do(b.Store(b.ParamAt(0, "r", Int), b.Constant(Int, 1)))));
        var outer = MethodOf(b, "Pass", isStatic: true, parameters: [OutOf(b, "q", Int)], body: b.Block(b.Do(b.Call(get, null, b.AddressOf(b.ParamAt(0, "q", Int), EmitRefKind.Out)))));
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [inner, outer])], [])));
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(PrintDeclared(module)));
    }
}
