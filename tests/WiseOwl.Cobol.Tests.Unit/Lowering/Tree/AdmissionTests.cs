// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The one admission predicate: it walks the tree that would be printed, takes a module whose every node is of a construct family, and declines a module for each distinct node of no family,
/// naming the COBOL statement the node lies in.
/// </summary>
public sealed class AdmissionTests
{
    [Fact]
    public void AModuleWhoseEveryNodeIsOfAFamily_IsTaken()
    {
        AdmissionResult result = Admission.Decide(Sound());
        Assert.True(result.Admitted);
        Assert.Empty(result.Reasons);
    }

    [Fact]
    public void ARealLoweredProgram_IsTaken()
    {
        EmitModule module = EmitTreeLoweringTests.Lowered(EmitTreeLoweringTests.Source
            .Replace("       PROCEDURE DIVISION.\n", "       LINKAGE SECTION.\n       01 G.\n           05 A PIC 9.\n           05 B PIC X(2).\n"
                + "       PROCEDURE DIVISION USING G.\n"));
        AdmissionResult result = Admission.Decide(module);
        Assert.True(result.Admitted, string.Join("\n", result.Reasons));
    }

    [Fact]
    public void ADecline_NamesTheCobolStatementTheNodeLiesIn()
    {
        var span = new StatementSpan("prog.cob", 12, 8, 12, 30, 15);
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Move);
        EmitStmt body = b.Statement(span, b.Block(b.Do(b.Call(WriteLine, null, new Constant(Str, "x")))));   // the constant is built outside every scope
        AdmissionResult result = Admission.Decide(new EmitModule([new EmitUnit("program P", b.Block(body))], b.Stamp(new ModuleDecl("M", [], []))));
        Assert.False(result.Admitted);
        AdmissionReason reason = Assert.Single(result.Reasons);
        Assert.Equal(span, reason.Span);
        Assert.Equal("a Constant was built outside every family scope (prog.cob:12)", reason.ToString());
    }

    [Fact]
    public void EveryDistinctNodeOfNoFamily_IsAReason()
    {
        // hand-built nodes of no family: an expression statement and its constant, twice, under a module declaration no scope stamped
        EmitStmt Unattributed() => new ExprStmt(new Constant(Int, 1));
        var module = new EmitModule([new EmitUnit("u", new Block([Unattributed(), Unattributed()]) { Origin = EmitFamily.ProgramShell })], new ModuleDecl("M", [], []));
        AdmissionResult result = Admission.Decide(module);
        Assert.False(result.Admitted);
        Assert.Equal(3, result.Reasons.Length);   // the module declaration, the expression statement and the constant, each once
        Assert.Equal(3, result.Reasons.Select(r => r.Text).Distinct().Count());
        Assert.All(result.Reasons, r => Assert.Contains("outside every family scope", r.Text, StringComparison.Ordinal));
    }
}
