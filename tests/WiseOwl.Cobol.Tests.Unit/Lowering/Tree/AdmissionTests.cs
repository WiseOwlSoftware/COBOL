// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The one admission predicate (kb/Work PB6838 plan section 3, PB6855). It walks the tree that would be printed: under auto a node of a family that is not Lowered declines
/// it, while an explicit back end takes every family; a node of no family declines under both; auto stops at the first decline and an explicit back end lists every distinct
/// one. The statuses are a snapshot a test states, so no row of the table is edited.
/// </summary>
public sealed class AdmissionTests
{
    private static readonly EmitFamilyStatuses Current = EmitFamilyStatuses.Current;

    /// <summary>The table in which no family is Lowered, whatever the live table says: the table each test below promotes one family from.</summary>
    private static readonly EmitFamilyStatuses NoneLowered =
        EmitFamilies.All.Aggregate(Current, static (table, row) => table.With(row.Family, EmitFamilyStatus.Converted));

    /// <summary>A module whose one statement, a write of <paramref name="family"/>, lies in the COBOL statement <paramref name="span"/>.</summary>
    private static EmitModule InStatement(EmitFamily family, StatementSpan span)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(family);
        EmitStmt body = b.Statement(span, b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "x")))));
        return new EmitModule([new EmitUnit("program P", b.Block(body))], b.Stamp(new ModuleDecl("M", [], [])));
    }

    [Fact]
    public void ANodeOfAFamilyNotLowered_DeclinesUnderAuto_NamingTheFamily_AndAnExplicitBackEndTakesIt()
    {
        AdmissionResult result = Admission.Decide(Sound(), AdmissionPolicy.Auto, NoneLowered);
        Assert.False(result.Admitted);
        AdmissionReason reason = Assert.Single(result.Reasons);
        Assert.Equal(EmitFamily.Display, reason.Family);
        Assert.Contains("the DISPLAY statement", reason.Text, StringComparison.Ordinal);
        Assert.True(Admission.Decide(Sound(), AdmissionPolicy.Explicit, NoneLowered).Admitted);
    }

    [Fact]
    public void Auto_TakesAModuleOnceEveryFamilyItHoldsIsLowered()
    {
        EmitModule module = Sound();   // every node of the Display family
        EmitFamilyStatuses lowered = NoneLowered.With(EmitFamily.Display, EmitFamilyStatus.Lowered);
        Assert.True(Admission.Decide(module, AdmissionPolicy.Auto, lowered).Admitted);
        Assert.Empty(Admission.Decide(module, AdmissionPolicy.Auto, lowered).Reasons);
        Assert.True(Admission.Decide(module, AdmissionPolicy.Explicit, lowered).Admitted);
    }

    [Fact]
    public void ADecline_NamesTheCobolStatementTheNodeLiesIn()
    {
        var span = new StatementSpan("prog.cob", 12, 8, 12, 30, 15);
        AdmissionResult result = Admission.Decide(InStatement(EmitFamily.Move, span), AdmissionPolicy.Auto, NoneLowered);
        Assert.False(result.Admitted);
        AdmissionReason reason = Assert.Single(result.Reasons);
        Assert.Equal(EmitFamily.Move, reason.Family);
        Assert.Equal(span, reason.Span);
        Assert.EndsWith("(prog.cob:12)", reason.ToString(), StringComparison.Ordinal);
    }

    [Fact]
    public void Auto_StopsAtTheFirstDecline_AnExplicitBackEndListsEveryDistinctOne()
    {
        // hand-built nodes of no family: an expression statement and its constant, twice, under a module declaration no scope stamped
        EmitStmt Unattributed() => new ExprStmt(new Constant(Int, 1));
        var module = new EmitModule([new EmitUnit("u", new Block([Unattributed(), Unattributed()]) { Origin = EmitFamily.ProgramShell })], new ModuleDecl("M", [], []));

        Assert.Single(Admission.Decide(module, AdmissionPolicy.Auto, NoneLowered).Reasons);
        ImmutableArray<AdmissionReason> all = Admission.Decide(module, AdmissionPolicy.Explicit, NoneLowered).Reasons;
        Assert.All(all, r => Assert.Equal(EmitFamily.None, r.Family));
        Assert.Equal(3, all.Length);   // the module declaration, the expression statement and the constant, each once
        Assert.Equal(all.Length, all.Select(r => (r.Family, r.Text)).Distinct().Count());
    }

    [Fact]
    public void ANodeOfNoFamily_Declines()
    {
        var handBuilt = new Constant(Int, 1);
        var module = new EmitModule([new EmitUnit("u", new ExprStmt(handBuilt) { Origin = EmitFamily.Display })], new ModuleDecl("M", [], []));
        AdmissionResult result = Admission.Decide(module, AdmissionPolicy.Explicit, Current.With(EmitFamily.Display, EmitFamilyStatus.Lowered));
        Assert.False(result.Admitted);
        Assert.Contains(result.Reasons, r => r.Family == EmitFamily.None && r.Text.Contains("outside every family scope", StringComparison.Ordinal));
    }

    [Fact]
    public void ARealLoweredProgram_IsDeclinedByAutoAtTheFirstFamilyBelowLowered_AndTakenByExplicit()
    {
        // a group parameter's copy-in into the group's storage was the last place-renderer text (kb/Work PB7251); it is a node now, like every other emitter's output
        EmitModule module = EmitTreeLoweringTests.Lowered(EmitTreeLoweringTests.Source
            .Replace("       PROCEDURE DIVISION.\n", "       LINKAGE SECTION.\n       01 G.\n           05 A PIC 9.\n           05 B PIC X(2).\n"
                + "       PROCEDURE DIVISION USING G.\n"));
        // auto stops at the first decline: the module header's unit, an empty block of the program shell, a family Converted and not Lowered
        AdmissionResult first = Admission.Decide(module, AdmissionPolicy.Auto);
        Assert.False(first.Admitted);
        Assert.Equal(EmitFamily.ProgramShell, Assert.Single(first.Reasons).Family);
        // explicit takes it: every family it holds is Converted
        AdmissionResult every = Admission.Decide(module, AdmissionPolicy.Explicit);
        Assert.True(every.Admitted, string.Join("\n", every.Reasons));
    }
}
