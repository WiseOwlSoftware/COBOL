// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>the EC-SORT-MERGE statement conditions at their <see cref="CobolSort"/> raise sites,
/// the runtime half the golden <c>conformance:cases/13.18.43-RECORD/pb1036_sort_merge_statement_ec</c> cannot isolate: which condition wins when
/// two are detected by one statement (docs/CONFORMANCE.md §3 D-SMA), that a raise leaves the statement's action
/// undone, and that checking off keeps the lenient behaviour byte for byte. Each test uses its own sort-merge
/// file name — the store is keyed by name — and restores every flag it sets.</summary>
public sealed class SortMergeStatementEcTests
{
    private static readonly CobolSort.Key[] OneCharKey = [new(0, 1, false, CobolSort.KeyClass.Alphanumeric, default)];

    private static string RaisedBy(Action action) => Assert.Throws<CobolFatalException>(action).EcName;

    private static List<string> Drain(string name)
    {
        var got = new List<string>();
        while (CobolSort.Return(name, out var record)) got.Add(record.Image);
        return got;
    }

    /// <summary>A RETURN in an executing input procedure is detected by §2023:14.9.40.4 GR10 (-ACTIVE) and by
    /// §2023:14.9.34.4 GR1 (EC-FLOW-RETURN, "any other time"): -ACTIVE is raised when it is enabled, EC-FLOW-RETURN
    /// only when -ACTIVE is not.</summary>
    [Fact]
    public void Return_InAnInputProcedure_RaisesActive_BeforeFlowReturn()
    {
        const string sd = "PB1036-UNIT-RET";
        CobolSort.Init(sd, OneCharKey);
        CobolSort.EnterProcedure(sd, output: false);
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.FlowReturn, true);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, true);
            Assert.Equal("EC-SORT-MERGE-ACTIVE", RaisedBy(() => CobolSort.ReturnStatement(sd, out _)));
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, false);
            Assert.Equal("EC-FLOW-RETURN", RaisedBy(() => CobolSort.ReturnStatement(sd, out _)));
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.FlowReturn, false);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, false);
            CobolSort.Close(sd);
        }
    }

    /// <summary>The RELEASE twin: §2023:14.9.40.4 GR13 (-ACTIVE) before §2023:14.9.32.4 GR1 (EC-FLOW-RELEASE), and the raise
    /// releases nothing.</summary>
    [Fact]
    public void Release_InAnOutputProcedure_RaisesActive_BeforeFlowRelease_AndReleasesNothing()
    {
        const string sd = "PB1036-UNIT-REL";
        CobolSort.Init(sd, OneCharKey);
        CobolSort.Sort(sd, duplicatesInOrder: false);
        CobolSort.EnterProcedure(sd, output: true);
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.FlowRelease, true);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, true);
            Assert.Equal("EC-SORT-MERGE-ACTIVE", RaisedBy(() => CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("X"), 0, 1)));
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, false);
            Assert.Equal("EC-FLOW-RELEASE", RaisedBy(() => CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("X"), 0, 1)));
            CobolSort.Rewind(sd);
            Assert.Empty(Drain(sd));
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.FlowRelease, false);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, false);
            CobolSort.Close(sd);
        }
    }

    /// <summary>§2023:13.18.43.4 GR14b: a size outside integer-2..integer-3 raises -RELEASE and "the execution of the
    /// RELEASE statement is unsuccessful". With checking off the record releases at the DEPENDING ON size exactly
    /// as the lenient reference modification <c>(1:size)</c> slices it.</summary>
    [Fact]
    public void ReleaseStatement_SizeOutsideTheRange_IsUnsuccessful_AndLenientWhenUnchecked()
    {
        const string sd = "PB1036-UNIT-SIZE";
        CobolSort.Init(sd, OneCharKey);
        CobolSort.EnterProcedure(sd, output: false);
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, true);
            Assert.Equal("EC-SORT-MERGE-RELEASE", RaisedBy(() => CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("AAAAA"), 2, 5, size: 9)));
            Assert.Equal("EC-SORT-MERGE-RELEASE", RaisedBy(() => CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("AAAAA"), 2, 5, size: 1)));
            CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("BBBBB"), 2, 5, size: 3);          // in range: released at 3
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, false);
            CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("CCCCC"), 2, 5, size: 7);          // unchecked: space-extended to 7
            CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("DDDDD"), 2, 5, size: -1);         // unchecked: a negative size is the whole area
            CobolSort.Sort(sd, duplicatesInOrder: false);
            Assert.Equal(["BBB", "CCCCC  ", "DDDDD"], Drain(sd));
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, false);
            CobolSort.Close(sd);
        }
    }

    /// <summary>§1985:VII.3.8.4 GR10: at COBOL-85, which has no exception checking, a record outside
    /// integer-2..integer-3 makes the RELEASE "unsuccessful" all the same — nothing is released and the statement answers
    /// false, so the SAME RECORD AREA store it gates is skipped too; a record in range is released as before. With
    /// checking on the condition is still raised first (the flag changes only the unchecked outcome).</summary>
    [Fact]
    public void ReleaseStatement_RangeFailsStatement_ReleasesNothing_WhenUnchecked()
    {
        const string sd = "PB5124-UNIT-SIZE";
        CobolSort.Init(sd, OneCharKey);
        CobolSort.EnterProcedure(sd, output: false);
        try
        {
            Assert.False(CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("AAAAA"), 3, 5, size: 2, rangeFailsStatement: true));
            Assert.False(CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("BBBBB"), 3, 5, size: 9, rangeFailsStatement: true));
            Assert.False(CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("CCCCC"), 3, 5, size: 0, rangeFailsStatement: true));
            Assert.True(CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("DDDDD"), 3, 5, size: 3, rangeFailsStatement: true));
            Assert.True(CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("EEEEE"), 3, 5, size: 5, rangeFailsStatement: true));
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, true);
            Assert.Equal("EC-SORT-MERGE-RELEASE",
                RaisedBy(() => CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("FFFFF"), 3, 5, size: 6, rangeFailsStatement: true)));
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, false);
            CobolSort.Sort(sd, duplicatesInOrder: false);
            Assert.Equal(["DDD", "EEEEE"], Drain(sd));
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, false);
            CobolSort.Close(sd);
        }
    }

    /// <summary>§2023:14.9.40.4 GR12b: the implicit USING release tests the size the record had when READ — larger
    /// than the largest record, or (variable-length SD) smaller than the smallest.</summary>
    [Fact]
    public void ImplicitRelease_TestsTheReadSize()
    {
        const string sd = "PB1036-UNIT-IMPL";
        CobolSort.Init(sd, OneCharKey);
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, true);
            Assert.Equal("EC-SORT-MERGE-RELEASE", RaisedBy(() => CobolSort.Release(sd, TransferRecord.Undivided("ABC"), readSize: 5, min: 0, max: 3)));
            Assert.Equal("EC-SORT-MERGE-RELEASE", RaisedBy(() => CobolSort.Release(sd, TransferRecord.Undivided("A"), readSize: 1, min: 2, max: 3)));
            CobolSort.Release(sd, TransferRecord.Undivided("ABC"), readSize: 3, min: 0, max: 3);
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, false);
            CobolSort.Release(sd, TransferRecord.Undivided("XYZ"), readSize: 5, min: 0, max: 3);        // unchecked: accepted as shaped
            CobolSort.Sort(sd, duplicatesInOrder: false);
            Assert.Equal(["ABC", "XYZ"], Drain(sd));
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeRelease, false);
            CobolSort.Close(sd);
        }
    }

    /// <summary>§2023:14.9.40.4 GR10: a SORT/MERGE executed while a procedure of an executing statement runs raises
    /// -ACTIVE BEFORE it touches a store, so an enclosing statement on the SAME file keeps its records.</summary>
    [Fact]
    public void Init_WhileAProcedureRuns_RaisesActive_AndLeavesTheEnclosingStoreIntact()
    {
        const string sd = "PB1036-UNIT-ACT";
        CobolSort.Init(sd, OneCharKey);
        CobolSort.EnterProcedure(sd, output: false);
        CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("Q"), 0, 1);
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, true);
            Assert.Equal("EC-SORT-MERGE-ACTIVE", RaisedBy(() => CobolSort.Init(sd, OneCharKey)));
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, false);
            CobolSort.Sort(sd, duplicatesInOrder: false);
            Assert.Equal(["Q"], Drain(sd));
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, false);
            CobolSort.Close(sd);
        }
    }

    /// <summary>§2023:14.9.24.4 GR6: a USING stream out of KEY order raises -SEQUENCE; the scan runs only while the
    /// condition is enabled, and an ordered input raises nothing.</summary>
    [Fact]
    public void Merge_AnOutOfOrderStream_RaisesSequence_OnlyWhenChecked()
    {
        const string sd = "PB1036-UNIT-SEQ";
        static void Load(string name, params string[][] streams)
        {
            CobolSort.Init(name, OneCharKey);
            foreach (var stream in streams)
            {
                CobolSort.NextInput(name);
                foreach (var r in stream) CobolSort.Release(name, TransferRecord.Undivided(r), r.Length, 0, 1);
            }
        }
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeSequence, true);
            Load(sd, ["A", "C"], ["B"]);
            CobolSort.Merge(sd);                                   // ordered: no raise
            Assert.Equal(["A", "B", "C"], Drain(sd));
            Load(sd, ["A", "C"], ["D", "B"]);
            Assert.Equal("EC-SORT-MERGE-SEQUENCE", RaisedBy(() => CobolSort.Merge(sd)));
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeSequence, false);
            Load(sd, ["A", "C"], ["D", "B"]);
            CobolSort.Merge(sd);                                   // unchecked: undefined, no raise
            Assert.Equal(4, Drain(sd).Count);
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeSequence, false);
            CobolSort.Close(sd);
        }
    }

    /// <summary>⛔ DRIFT: every Table 13 EC-SORT-MERGE-* name the implementation raises itself has a FLAGGED fatal
    /// gate row, so <c>&gt;&gt;TURN … CHECKING ON</c> arms a raise site — a family left unwired stays green
    /// in the suite. -IMP is the implementor's own name, which
    /// Wise Owl COBOL never raises (docs/CONFORMANCE.md §7, DOC-A.1-100). A new EC-SORT-MERGE-* row in the catalog
    /// fails here until it is wired.</summary>
    [Fact]
    public void EverySortMergeCondition_HasAFlaggedFatalGate()
    {
        var family = ExceptionCatalog.Level3Rows
            .Where(r => ExceptionCatalog.UnderLevel2(r.Name, "EC-SORT-MERGE") && r.Name != "EC-SORT-MERGE-IMP")
            .ToList();
        Assert.Equal(5, family.Count);   // ACTIVE, FILE-OPEN, RELEASE, RETURN, SEQUENCE — Table 13's five
        foreach (var row in family)
            Assert.True(row is { Gate: not null, ThrownByOperand: false, IsFatal: true } && EcCheckingEmitter.Gates.Contains(row), $"{row.Name} has no fatal statement guard that sets it");
    }

    /// <summary>§2023:14.6.13.1.3 GR2 keys on the statement that EXECUTED: a condition a SORT/MERGE statement entry raises
    /// carries <see cref="CobolFatalException.RaisedBySortMerge"/> — the mark the SORT/MERGE guard disposes of by
    /// the verb — and the same name raised by the RELEASE statement does not; only SORT and MERGE guards consult it.</summary>
    [Fact]
    public void TheStatementsOwnRaise_IsMarked_TheReleaseStatementsIsNot()
    {
        const string sd = "PB1036-UNIT-MARK";
        CobolSort.Init(sd, OneCharKey);
        CobolSort.Sort(sd, duplicatesInOrder: false);
        CobolSort.EnterProcedure(sd, output: true);
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, true);
            Assert.True(Assert.Throws<CobolFatalException>(() => CobolSort.Init("PB1036-UNIT-MARK-2", OneCharKey)).RaisedBySortMerge);
            Assert.False(Assert.Throws<CobolFatalException>(() => CobolSort.ReleaseStatement(sd, TransferRecord.Undivided("X"), 0, 1)).RaisedBySortMerge);
        }
        finally
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeActive, false);
            CobolSort.Close(sd);
        }
        static BoundStatement Node(Type t) => (BoundStatement)System.Runtime.CompilerServices.RuntimeHelpers.GetUninitializedObject(t);
        Assert.True(EcCheckingEmitter.VerbDisposes(Node(typeof(BoundSort)), 2023));
        Assert.True(EcCheckingEmitter.VerbDisposes(Node(typeof(BoundMerge)), 2023));
        Assert.False(EcCheckingEmitter.VerbDisposes(Node(typeof(BoundRelease)), 2023));
    }

    /// <summary>§2023:14.6.13.1.3 GR2 exists only from 2023 (VCR row 7.133): §2014:14.6.12.1.2 item 2 and
    /// §2002:14.5.12.1.2 GR2 run the declarative and then terminate the run unit, so below 2023 no SORT or MERGE guard,
    /// and no implicit-transfer hook, hands a fatal condition to the verb.</summary>
    [Theory]
    [InlineData(2002, false)]
    [InlineData(2014, false)]
    [InlineData(2023, true)]
    public void TheVerbDisposesItsFatalConditions_OnlyFrom2023(int dialectLevel, bool disposes)
    {
        static BoundStatement Node(Type t) => (BoundStatement)System.Runtime.CompilerServices.RuntimeHelpers.GetUninitializedObject(t);
        Assert.Equal(disposes, EcCheckingEmitter.VerbDisposes(Node(typeof(BoundSort)), dialectLevel));
        Assert.Equal(disposes, EcCheckingEmitter.VerbDisposes(Node(typeof(BoundMerge)), dialectLevel));
        Assert.Equal(disposes, EcCheckingEmitter.SortMergeDisposesFatalConditions(dialectLevel));
        Assert.False(EcCheckingEmitter.VerbDisposes(Node(typeof(BoundRelease)), dialectLevel));
    }

    /// <summary>§2002:14.8.36.3 GR14c and §2023:14.9.40.4 GR15: the GIVING WRITE's boundary status ('24' or '34') ends the
    /// writing and the SORT continues, so at EVERY edition the generated disposition breaks on the boundary BEFORE the
    /// uncovered-fatal termination (DOC-A.1-103), and the termination names its as-if statement. Below 2023 only the
    /// verb rule (__verbRule) is off (§2002:14.5.12.1.2, §2014:14.6.12.1.2): the deferral of the termination to the
    /// verb's disposition stays.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheGivingWriteBoundary_PrecedesTheUncoveredTermination_AtEveryEdition(int dialectLevel)
    {
        const string source = """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PB5612R1.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT OUTF ASSIGN TO "pb5612r1.dat".
                       SELECT SW ASSIGN TO "pb5612r1.wrk".
                   DATA DIVISION.
                   FILE SECTION.
                   FD OUTF.
                   01 OUT-REC PIC X(4).
                   SD SW.
                   01 SW-REC PIC X(4).
                   WORKING-STORAGE SECTION.
                   PROCEDURE DIVISION.
                   MAIN-P.
                       SORT SW ON ASCENDING KEY SW-REC
                           INPUT PROCEDURE P-IN GIVING OUTF.
                       STOP RUN.
                   P-IN.
                       RELEASE SW-REC.
            """;
        string path = Path.Combine(Path.GetTempPath(), $"pb5612r1_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        string cs;
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(dialectLevel) });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            cs = RoslynBackend.Render(new CompilationGroupBinder().Bind(tree!, new EditionContext(EditionInfo.Of(dialectLevel)), parsed.Directives), "DRIFTPROBE");
        }
        finally { FileHarness.TryDelete(path); }
        int boundary = cs.IndexOf("== \"24\"", StringComparison.Ordinal);
        int termination = cs.IndexOf("TerminateOnUncoveredFatalStatus(\"PB5612R1::OUTF\", \"SORT GIVING implicit WRITE\")", StringComparison.Ordinal);
        Assert.True(boundary >= 0 && termination > boundary, "the boundary break must precede the termination:\n" + cs);
        Assert.Contains("GIVING implicit WRITE", cs);
        Assert.DoesNotContain("\"SORT/MERGE\"", cs);
    }

    /// <summary>§2023:14.9.40.4 GR9 / §2023:14.9.24.4 GR7, GR12 raise -FILE-OPEN only for a file "in an open mode": a
    /// connector that is not open — here one never even registered — raises nothing although checking is on. The
    /// raising arm needs a live connector and is witnessed end to end by the golden's cases A and B.</summary>
    [Fact]
    public void FileNotOpen_AConnectorThatIsNotOpen_RaisesNothing()
    {
        try
        {
            RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeFileOpen, true);
            CobolSort.FileNotOpen("PB1036-UNIT-SD", "PB1036-UNIT-NEVER-REGISTERED");
        }
        finally { RunUnit.Current.Exceptions.SetChecking(CheckedCondition.SortMergeFileOpen, false); }
    }
}
