// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The guard of a statement under exception checking (§2023:7.3.25.4 GR6) costs the same code whatever number of conditions its line enables: the conditions are one operand, the names one
/// constant. The run-time half is held to the rules it states: §2023:14.6.13.1.1 (a condition is raised only where its checking is enabled) and §2023:14.6.13.1.3 (one dispatch per raise).
/// </summary>
public sealed class StatementGuardTests : WiseOwlCobolTestBase
{
    // ── the code ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private const int Count = 40;

    private List<EmitNode> Nodes(string turned, string statement)
    {
        string path = Path.Combine(TempDir, "guard.cob");
        File.WriteAllText(path, $"""
            >>TURN {turned} CHECKING ON
            IDENTIFICATION DIVISION.
            PROGRAM-ID. GUARD.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 TB.
               05 E PIC 9(3) OCCURS 5 VALUE 3.
            01 K PIC 9 VALUE 1.
            01 T PIC 9(9) VALUE 0.
            PROCEDURE DIVISION.
            MAIN-P.
            {string.Concat(Enumerable.Repeat("    " + statement + "\n", Count))}    STOP RUN.
            """);
        EmitModule? lowered = null;
        var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023), Path.Combine(TempDir, "guard.dll"), SourceFormat: InitialReferenceFormat.Free),
            new SrmBackend { BodyBound = int.MaxValue, Lowered = module => lowered = module });
        Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
        var nodes = new List<EmitNode>();
        foreach (var method in lowered!.Declaration.Types.SelectMany(type => type.Methods).Where(m => m.Name == "__Dispatch"))
            EmitWalk.Walk(method.Body!, node => { nodes.Add(node); return true; });
        return nodes;
    }

    private static int Clauses(List<EmitNode> nodes) => nodes.OfType<Try>().Sum(t => t.Catches.Length + (t.Finally is null ? 0 : 1));

    /// <summary>A statement that a fatal and a nonfatal condition guard, against the same statement under EC-ALL: some twenty conditions, and no more code but what the checks of its own operands
    /// add.</summary>
    [Theory]
    [InlineData("MOVE E(K) TO T")]
    [InlineData("DISPLAY T")]
    [InlineData("PERFORM 2 TIMES CONTINUE END-PERFORM")]
    public void TheCodeOfAGuard_DoesNotGrowWithTheConditionsEnabled(string statement)
    {
        var (two, all) = (Nodes("EC-BOUND-SUBSCRIPT EC-DATA-CONVERSION", statement), Nodes("EC-ALL", statement));
        Assert.True(all.Count <= two.Count + 6 * Count, $"{Count} statements are {two.Count} nodes under two conditions and {all.Count} under all");
        Assert.Equal(Clauses(two), Clauses(all));
    }

    /// <summary>One size error try for a statement whose stores are its receivers' own.</summary>
    [Fact]
    public void AnArithmeticStatement_OfOneReceiver_HasOneSizeErrorTry()
    {
        var tries = Nodes("EC-SIZE", "ADD 1 TO T").OfType<Try>().Where(t => t.Catches.Any(c => c.ExceptionType == RuntimeRefs.Types.CobolSizeError)).ToList();
        Assert.Equal(Count, tries.Count);
    }

    // ── the run time ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The conditions a statement enables are added to those in force, and leaving the statement brings back exactly what was in force.</summary>
    [Fact]
    public void BeginChecking_AddsToWhatIsInForce_AndTheRestoreTakesItAway()
    {
        var conditions = Enum.GetValues<CheckedCondition>();
        Assert.True(conditions.Length > 64, "no condition is in the high half: the test shows nothing");
        foreach (var condition in conditions)
        {
            var engine = new ExceptionEngine(new ModuleStack());
            engine.SetChecking(CheckedCondition.BoundRefMod, true);
            var (low, high) = CheckingFlags.Encode([condition]);
            var before = engine.BeginChecking(low, high);
            foreach (var other in conditions) Assert.Equal(other == condition || other == CheckedCondition.BoundRefMod, engine.IsChecked(other));
            engine.RestoreChecking(before);
            foreach (var other in conditions) Assert.Equal(other == CheckedCondition.BoundRefMod, engine.IsChecked(other));
        }
        var every = CheckingFlags.Encode(conditions);
        var all = new ExceptionEngine(new ModuleStack());
        all.BeginChecking(every.Low, every.High);
        Assert.All(conditions, condition => Assert.True(all.IsChecked(condition)));
    }

    /// <summary>A name is in a list as a whole name: Table 13 has names that begin others (EC-LOCALE-INVALID, EC-LOCALE-INVALID-PTR).</summary>
    [Fact]
    public void AList_HoldsWholeNames()
    {
        var names = ExceptionCatalog.Level3Rows.Select(row => row.Name).ToList();
        string list = ExceptionNameList.Of(names);
        Assert.All(names, name => Assert.True(ExceptionNameList.Contains(list, name)));
        Assert.All(names, name => Assert.True(ExceptionNameList.Contains(name, name)));
        Assert.All(names, name => Assert.False(ExceptionNameList.Contains(ExceptionNameList.Of(names.Where(other => other != name)), name), name));
        Assert.False(ExceptionNameList.Contains(list, ""));
        Assert.False(ExceptionNameList.Contains("", "EC-SIZE-OVERFLOW"));
    }

    /// <summary>§2023:14.6.13.1.3 #7: a condition is dispatched once, so a guard takes one of its names that no guard has processed.</summary>
    [Fact]
    public void AGuard_ProcessesItsNames_Once()
    {
        var raised = new CobolFatalException("EC-LOCALE-INVALID", "a test");
        Assert.True(raised.IsProcessedBy("EC-BOUND-PTR EC-LOCALE-INVALID"));
        Assert.False(raised.IsProcessedBy("EC-BOUND-PTR EC-LOCALE-INVALID-PTR"));
        raised.Dispatched = true;
        Assert.False(raised.IsProcessedBy("EC-BOUND-PTR EC-LOCALE-INVALID"));
    }

    /// <summary>§2023:14.7.4.3 GR7's condition is EC-SIZE-TRUNCATION, and a condition is raised only where checking for it is enabled (§2023:14.6.13.1.1).</summary>
    [Fact]
    public void ASizeError_IsTakenByItsName_TheProhibitedInexactOneToo()
    {
        Assert.True(CobolSizeError.ZeroDivide().IsTakenBy("EC-SIZE-OVERFLOW EC-SIZE-ZERO-DIVIDE"));
        Assert.False(CobolSizeError.ZeroDivide().IsTakenBy("EC-SIZE-OVERFLOW"));
        Assert.False(CobolSizeError.ProhibitedInexact().IsTakenBy("EC-SIZE-OVERFLOW"));
        Assert.True(CobolSizeError.ProhibitedInexact().IsTakenBy("EC-SIZE-OVERFLOW EC-SIZE-TRUNCATION"));
    }

    /// <summary>The termination names the statement the status names (§2023:15.32.3 RV2, entered only with WITH LOCATION) and is marked processed.</summary>
    [Fact]
    public void ASizeErrorNotResumed_NamesTheStatement_AndIsProcessed()
    {
        var engine = new ExceptionEngine(new ModuleStack());
        engine.Set("EC-SIZE-TRUNCATION", true);
        var bare = engine.SizeErrorNotResumed("EC-SIZE-TRUNCATION");
        Assert.True(bare.Dispatched);
        Assert.Equal("EC-SIZE-TRUNCATION", bare.EcName);
        Assert.DoesNotContain(" in ADD", bare.Message, StringComparison.Ordinal);
        engine.EnterStatement("ADD       ", "P; ; 8", ["EC-SIZE-TRUNCATION"]);
        engine.Set("EC-SIZE-TRUNCATION", true);
        Assert.EndsWith(" in ADD", engine.SizeErrorNotResumed("EC-SIZE-TRUNCATION").Message, StringComparison.Ordinal);
    }
}
