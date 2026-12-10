// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The type pattern and the disjunction of two patterns (kb/Work PB6909; DESIGN-emit-tree.md section 2, rule B13): the exception-object selector's
/// <c>if (__obj is A or __FACTORY_A) return …;</c>. Each shape the checker passes is C# Roslyn compiles, printed as the emitter writes it; the planted defects are
/// <see cref="EmitDeclarationRulesTests"/>' B13 to B13c.
/// </summary>
public sealed class TypePatternTests
{
    private static readonly ModuleType A = new("A");
    private static readonly ModuleType B = new("B");

    /// <summary><c>static int Select(object? o) { if (o is A or B) return 1; if (o is (A or B) and { }) return 2; if (o is B) return 3; return -3; }</c> over two declared
    /// sealed classes.</summary>
    private static EmitModule Selector()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        var o = b.Stamp(new ParameterDecl("o", Obj, Nullability.Nullable, null));
        EmitExpr O() => b.Load(b.ParamAt(0, "o", Obj));
        var select = MethodOf(b, "Select", Int, isStatic: true, parameters: [o], body: b.Block(
            b.If(b.IsPattern(O(), b.OrPattern(b.TypePattern(A), b.TypePattern(B))), b.Block(b.Return(b.Constant(Int, 1)))),
            b.If(b.IsPattern(O(), b.AndPattern(b.OrPattern(b.TypePattern(A), b.TypePattern(B)), b.PropertyPattern())), b.Block(b.Return(b.Constant(Int, 2)))),
            b.If(b.IsPattern(O(), b.TypePattern(B)), b.Block(b.Return(b.Constant(Int, 3)))),
            b.Return(b.Constant(Int, -3))));
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "A"), TypeOf(b, "B"), TypeOf(b, "C", methods: [select])], [])));
    }

    [Fact]
    public void TypePatterns_AndTheirDisjunction_AreClean_AndCompile()
    {
        var module = Selector();
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains("o is A or B", text, StringComparison.Ordinal);
        Assert.Contains("o is B", text, StringComparison.Ordinal);
    }

    /// <summary>C# binds <c>and</c> tighter than <c>or</c>: a disjunction that is an operand of a conjunction is parenthesized, or <c>A or B and { }</c> would test
    /// <c>A or (B and { })</c>.</summary>
    [Fact]
    public void ADisjunctionUnderAConjunction_IsParenthesized()
    {
        string text = PrintDeclared(Selector());
        Assert.Contains("o is (A or B) and { }", text, StringComparison.Ordinal);
    }

    /// <summary>An object class the module writes as text (<see cref="EmitModule.OoTypes"/>) is a reference type a pattern may test, in a declared body and in a fragment of
    /// unconverted text alike; a module type that is neither declared nor one of them is refused, since it may be a record struct.</summary>
    [Theory]
    [InlineData(true, false)]
    [InlineData(false, true)]
    public void AnObjectTypeTheModuleWritesAsText_IsAReferenceTheTypePatternMayTest(bool listed, bool refused)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        var oo = new ModuleType("CY");
        var o = b.Stamp(new ParameterDecl("o", Obj, Nullability.Nullable, null));
        var select = MethodOf(b, "Select", Bool, isStatic: true, parameters: [o], body: b.Block(
            b.Return(b.IsPattern(b.Load(b.ParamAt(0, "o", Obj)), b.OrPattern(b.TypePattern(oo), b.TypePattern(new ModuleType("__FACTORY_CY")))))));
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [select])], [])), listed ? ["CY", "__FACTORY_CY"] : []);
        var findings = EmitTreeChecker.Check(module);
        Assert.Equal(refused, findings.Any(f => f.Message.StartsWith("B13:", StringComparison.Ordinal)));

        var fragmentFindings = new List<EmitTreeFinding>();
        EmitBodyChecker.ForFragment(new Dictionary<string, TypeDecl>(StringComparer.Ordinal), fragmentFindings, "fragment",
            listed ? new HashSet<string>(["CY", "__FACTORY_CY"], StringComparer.Ordinal) : new HashSet<string>(StringComparer.Ordinal))
            .CheckFragment(b.IsPattern(b.Load(b.ParamAt(0, "o", Obj)), b.TypePattern(oo)));
        Assert.Equal(refused, fragmentFindings.Any(f => f.Message.StartsWith("B13:", StringComparison.Ordinal)));
    }
}
