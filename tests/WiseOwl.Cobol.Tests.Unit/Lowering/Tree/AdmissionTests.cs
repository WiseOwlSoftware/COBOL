// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The one admission predicate (kb/Work PB6838 plan section 3, PB6855). It walks the tree that would be printed: a raw-text node declines the module whatever the family
/// table says; a node of a family below the policy's floor declines it (Lowered under auto, Converted under an explicit back end); auto stops at the first decline and an
/// explicit back end lists every distinct one; a node of no family declines. The statuses are a snapshot a test states, so no row of the table is edited.
/// </summary>
public sealed class AdmissionTests
{
    private static readonly EmitFamilyStatuses Current = EmitFamilyStatuses.Current;

    /// <summary>The table in which every family is Unconverted: the floor each test below moves one family from, whatever the live table says.</summary>
    private static readonly EmitFamilyStatuses Unconverted =
        EmitFamilies.All.Aggregate(Current, static (table, row) => table.With(row.Family, EmitFamilyStatus.Unconverted));

    private static EmitModule Raw(EmitFamily family, StatementSpan? span = null)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(family);
        EmitStmt hatch = new UnconvertedStatements([], "WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs#MoveEmitter.Emit") { Origin = family };
        EmitStmt body = span is null ? b.Block(hatch) : b.Statement(span, b.Block(hatch));
        return new EmitModule([new EmitUnit("program P", b.Block(body))], b.Stamp(new ModuleDecl("M", [], [])));
    }

    [Fact]
    public void ANodeOfAnUnconvertedFamily_DeclinesUnderBothPolicies_NamingTheFamily()
    {
        foreach (AdmissionPolicy policy in Enum.GetValues<AdmissionPolicy>())
        {
            AdmissionResult result = Admission.Decide(Sound(), policy, Unconverted);
            Assert.False(result.Admitted);
            AdmissionReason reason = result.Reasons[0];
            Assert.Equal(EmitFamily.Display, reason.Family);
            Assert.Contains("the DISPLAY statement", reason.Text, StringComparison.Ordinal);
        }
    }

    [Fact]
    public void TheFloor_IsConvertedForAnExplicitBackEnd_AndLoweredForAuto()
    {
        EmitModule module = Sound();   // every node of the Display family
        EmitFamilyStatuses converted = Unconverted.With(EmitFamily.Display, EmitFamilyStatus.Converted);
        Assert.True(Admission.Decide(module, AdmissionPolicy.Explicit, converted).Admitted);
        Assert.False(Admission.Decide(module, AdmissionPolicy.Auto, converted).Admitted);
        EmitFamilyStatuses lowered = Unconverted.With(EmitFamily.Display, EmitFamilyStatus.Lowered);
        Assert.True(Admission.Decide(module, AdmissionPolicy.Auto, lowered).Admitted);
        Assert.True(Admission.Decide(module, AdmissionPolicy.Explicit, lowered).Admitted);
        Assert.Empty(Admission.Decide(module, AdmissionPolicy.Auto, lowered).Reasons);
    }

    [Fact]
    public void ARawTextNode_Declines_WhateverTheTableSays_NamingItsEmitterAndStatement()
    {
        EmitFamilyStatuses everyFamilyLowered = Current;
        foreach (EmitFamilyRow row in EmitFamilies.All) everyFamilyLowered = everyFamilyLowered.With(row.Family, EmitFamilyStatus.Lowered);
        var span = new StatementSpan("prog.cob", 12, 8, 12, 30, 15);
        foreach (AdmissionPolicy policy in Enum.GetValues<AdmissionPolicy>())
        {
            AdmissionResult result = Admission.Decide(Raw(EmitFamily.Move, span), policy, everyFamilyLowered);
            Assert.False(result.Admitted);
            AdmissionReason reason = Assert.Single(result.Reasons);
            Assert.Equal(EmitFamily.Move, reason.Family);
            Assert.Equal("WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs#MoveEmitter.Emit", reason.Site);
            Assert.Equal(span, reason.Span);
            Assert.Contains("the MOVE statement still recorded as raw C# text by", reason.Text, StringComparison.Ordinal);
        }
        AdmissionReason hatch = Admission.Decide(Raw(EmitFamily.Unconverted), AdmissionPolicy.Auto).Reasons.Single();
        Assert.StartsWith("raw C# text recorded by WiseOwl.Cobol.Lowering/Verbs/MoveEmitter.cs#MoveEmitter.Emit", hatch.Text, StringComparison.Ordinal);
        Assert.Null(hatch.Span);
    }

    [Fact]
    public void Auto_StopsAtTheFirstDecline_AnExplicitBackEndListsEveryDistinctOne()
    {
        var b = new EmitBuilder();
        EmitStmt Of(EmitFamily f)
        {
            using (b.Family(f)) return b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "x"))));
        }
        EmitModule module;
        using (b.Family(EmitFamily.ProgramShell))
            module = new EmitModule([new EmitUnit("u", b.Block(Of(EmitFamily.Display), Of(EmitFamily.Move), Of(EmitFamily.Display)))], b.Stamp(new ModuleDecl("M", [], [])));

        Assert.Single(Admission.Decide(module, AdmissionPolicy.Auto, Unconverted).Reasons);
        ImmutableArray<AdmissionReason> all = Admission.Decide(module, AdmissionPolicy.Explicit, Unconverted).Reasons;
        Assert.Equal([EmitFamily.Display, EmitFamily.Move, EmitFamily.ProgramShell], all.Select(r => r.Family).Distinct());
        Assert.Equal(all.Length, all.Select(r => (r.Family, r.Text, r.Site)).Distinct().Count());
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
    public void ARealLoweredProgram_IsDeclined_ByTheEmitterThatStillWritesItsText()
    {
        // a report's description is emitter text still (the REPORT SECTION's family waits to be converted)
        EmitModule module = EmitTreeLoweringTests.Lowered(EmitTreeLoweringTests.Source
            .Replace("       DATA DIVISION.\n", "       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n           SELECT F ASSIGN TO \"r.txt\".\n"
                + "       DATA DIVISION.\n       FILE SECTION.\n       FD F REPORT IS RPT.\n")
            .Replace("       PROCEDURE DIVISION.\n", "       REPORT SECTION.\n       RD RPT PAGE LIMIT 66.\n       01 TYPE DETAIL LINE 1.\n"
                + "           05 COLUMN 1 PIC X(2) VALUE \"HI\".\n       PROCEDURE DIVISION.\n"));
        // auto stops at the first decline: the module header's unit, an empty block of the program shell, a family still unconverted
        AdmissionResult first = Admission.Decide(module, AdmissionPolicy.Auto);
        Assert.False(first.Admitted);
        Assert.Equal(EmitFamily.ProgramShell, Assert.Single(first.Reasons).Family);
        // explicit reports every decline, among them each emitter that still records text
        AdmissionResult every = Admission.Decide(module, AdmissionPolicy.Explicit);
        Assert.False(every.Admitted);
        Assert.Contains(every.Reasons, r => r.Site is not null && Regex.IsMatch(r.Site, @"^WiseOwl\.Cobol\.Lowering/(\w+/)*[\w.]+\.cs#\w+$")
            && r.Text.Contains("raw C# text", StringComparison.Ordinal));
    }
}
