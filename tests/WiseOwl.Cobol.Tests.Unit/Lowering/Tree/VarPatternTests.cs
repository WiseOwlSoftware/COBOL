// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The var pattern (kb/Work PB7244; DESIGN-emit-tree.md section 2, rule B16): the 1985 and 2002 sign holder's <c>(sender is var __sg0 ? store : default!)</c>, which reads
/// the sender once (§1985:VI.6.19.4 GR2) into the designation both the store and the sign test read. The shape the checker passes is C# Roslyn compiles; a var pattern with no
/// designation, or inside another pattern, is refused.
/// </summary>
public sealed class VarPatternTests
{
    /// <summary><c>static int Twice(int n) { return n + 1 is var v ? v + v : 0; }</c>, or the pattern <paramref name="pattern"/> with or without the designation.</summary>
    private static EmitModule Twice(Func<EmitBuilder, EmitPattern>? pattern = null, bool designated = true)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.ProgramShell);
        var n = b.Stamp(new ParameterDecl("n", Int, Nullability.Oblivious, null));
        var v = b.NewLocal("v", Int);
        EmitExpr V() => b.Load(b.LocalAt(v));
        var subject = b.Binary(BinaryOp.Add, b.Load(b.ParamAt(0, "n", Int)), b.Constant(Int, 1));
        var test = b.IsPattern(subject, pattern?.Invoke(b) ?? b.VarPattern(), designated ? v : null);
        var twice = MethodOf(b, "Twice", Int, isStatic: true, parameters: [n], body: b.Block(
            b.Return(b.Conditional(test, designated ? b.Binary(BinaryOp.Add, V(), V()) : b.Constant(Int, 2), b.Constant(Int, 0)))));
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [twice])], [])));
    }

    [Fact]
    public void ADesignatedVarPattern_IsClean_AndCompiles()
    {
        var module = Twice();
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains("((n + 1) is var v) ? (v + v) : 0", text, StringComparison.Ordinal);
    }

    [Fact]
    public void AVarPattern_WithNoDesignation_IsRefused()
    {
        Assert.Contains(EmitTreeChecker.Check(Twice(designated: false)), f => f.Message.StartsWith("B16:", StringComparison.Ordinal));
    }

    [Fact]
    public void AVarPattern_InsideAnotherPattern_IsRefused()
    {
        var findings = EmitTreeChecker.Check(Twice(b => b.AndPattern(b.VarPattern(), b.RelationalPattern(BinaryOp.Greater, b.Constant(Int, 0))), designated: false));
        Assert.Contains(findings, f => f.Message.StartsWith("B16:", StringComparison.Ordinal));
    }
}
