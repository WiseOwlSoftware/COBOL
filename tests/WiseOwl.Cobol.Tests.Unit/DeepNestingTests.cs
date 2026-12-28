// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Lowering.DataDivision;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Regression for the deeply-nested-group emission blowup (DEVLOG 502): a CCVS NC test (NC126A/NC207A/NC246A) nests a
/// group ~49 levels deep with a leaf and a subgroup at each level. The DATA-DIVISION emitter recomputed each node's
/// physical width and composed initializer independently, each recursing — O(2^depth) time, so the compiler HUNG.
/// <see cref="PhysicalModel"/> now memoizes the per-item physical-field list, making emission linear.
/// <para>⛔ This test measures the GROWTH RATE, never the clock. It does not time a compile
/// against a ceiling, because a loaded hosted CI runner turns that red with no compiler
/// change. It counts the work the memo bounds —
/// <see cref="PhysicalModel.ListBuilds"/>, one physical-field list per group plus the root forest — at two depths and
/// asserts it grows by exactly one list per added level. The depths are deliberately SMALL: were the memo to regress,
/// depth 16 still finishes in about a second unmemoized (~2^16 builds), so the test FAILS with the count instead of
/// hanging the run; the 49-level CCVS programs themselves stay covered end to end by the NIST leg.</para>
/// </summary>
public sealed class DeepNestingTests : WiseOwlCobolTestBase
{
    [Fact]
    public void DeeplyNestedGroup_EmissionWorkIsLinearInDepth()
    {
        int shallow = ListBuildsAt(8), deep = ListBuildsAt(16);

        // depth d declares d-1 groups (G, GL-2 … GL-(d-1)); the memo builds one list per group plus the root forest.
        Assert.True(shallow <= 8 + 1, $"depth 8 built {shallow} physical-field lists; the memo allows at most 9");
        Assert.True(deep <= 16 + 1, $"depth 16 built {deep} physical-field lists; the memo allows at most 17 — "
            + "the nested-group emission blowup (DEVLOG 502) has regressed");
        Assert.Equal(16 - 8, deep - shallow);   // one more list per added nesting level — linear, not doubling
    }

    /// <summary>A chain of nested VARIABLE-LENGTH groups (each holds the next, the innermost a
    /// <c>PIC X DYNAMIC LENGTH</c> leaf, §2023:8.5.1.10) is classified once per group. Unmemoized, the classification of a
    /// nested member asked the nested group's own twice per level (its fixed width and its component count), so one call
    /// at depth D classified 2^(D+1)-1 groups and a 23-level chain took 93 s to compile. The count, never the clock.</summary>
    [Fact]
    public void DeeplyNestedVariableLengthGroup_ClassificationIsLinearInDepth()
    {
        int shallow = VarPartsBuildsAt(8), deep = VarPartsBuildsAt(16);

        // depth d declares d groups (G1 … Gd), each a variable-length group the codec classifies once.
        Assert.True(deep <= 16, $"depth 16 classified {deep} variable-length groups; the memo allows at most 16 — "
            + "GroupImageCodec.VarParts recomputes nested groups again (kb/Work PB6263)");
        Assert.Equal(16 - 8, deep - shallow);   // one more classification per added nesting level — linear, not doubling
    }

    /// <summary>An inline invocation nested as the argument of another, of a method name for which the class inherits two methods (§2023:9.3.6), is bound on trial once,
    /// however many methods of however many invocations around it are asked about, and what is bound on trial leaves no temporary: the bindings and the record
    /// storage grow by the same amount with each level.</summary>
    [Fact]
    public void NestedInlineInvocation_OfANameWithTwoMethods_IsBoundInProportionToItsDepth()
    {
        var (binds5, records5) = NestedInvocationAt(5);
        var (binds10, records10) = NestedInvocationAt(10);
        var (binds20, records20) = NestedInvocationAt(20);
        Assert.True(binds10 > binds5);
        Assert.Equal(2 * (binds10 - binds5), binds20 - binds10);
        Assert.Equal(2 * (records10 - records5), records20 - records10);
    }

    /// <summary>Compile <c>o :: "mm" (o :: "mm" (… n))</c> nested to <paramref name="depth"/> and return how often an invocation was bound against a method, and how many
    /// records the program's storage has.</summary>
    private (int Binds, int Records) NestedInvocationAt(int depth)
    {
        static string ClassOf(string name, string picture) => $"""
            IDENTIFICATION DIVISION.
            CLASS-ID. {name} INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. mm.
            DATA DIVISION.
            LINKAGE SECTION.
            01 k PIC {picture}.
            01 r PIC {picture}.
            PROCEDURE DIVISION USING k RETURNING r.
                MOVE k TO r.
            END METHOD mm.
            END OBJECT.
            END CLASS {name}.

            """;
        string nested = "n";
        for (int i = 0; i < depth; i++) nested = $"o :: \"mm\"\n ({nested})";
        string source = ClassOf("AA", "9(4)") + ClassOf("BB", "X(4)") + $"""
            IDENTIFICATION DIVISION.
            CLASS-ID. CC INHERITS FROM AA BB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS AA
                CLASS BB.
            END CLASS CC.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. NESTINV{depth}.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS CC.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 o USAGE OBJECT REFERENCE CC.
            01 n PIC 9(4) VALUE 5.
            PROCEDURE DIVISION.
            MAIN.
                INVOKE CC "NEW" RETURNING o.
                MOVE {nested} TO n.
                STOP RUN.
            END PROGRAM NESTINV{depth}.
            """;
        string srcPath = Path.Combine(TempDir, $"nestinv{depth}.cob");
        File.WriteAllText(srcPath, source);
        int binds = 0;
        var models = new List<PhysicalModel>();
        MethodSearchBinder.BindObserver.Value = () => binds++;   // AsyncLocal: only this test's own compilation reports here
        PhysicalModel.Observer.Value = models.Add;
        try
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(srcPath, EditionInfo.Latest, Path.Combine(TempDir, $"nestinv{depth}.dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(result.Success, $"depth-{depth} compile failed: {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        }
        finally
        {
            MethodSearchBinder.BindObserver.Value = null;
            PhysicalModel.Observer.Value = null;
        }
        return (binds, models.Sum(m => m.RootPhysicals().Count));
    }

    /// <summary>The storage forest is laid out once per unit, however many statements and sections ask for a VALUE recipe, a seed or a
    /// field: a report item's VALUE, SET condition-name TO TRUE, INITIALIZE TO VALUE and a LOCAL-STORAGE record share one model.</summary>
    [Fact]
    public void AUnitWithEveryReaderOfTheDataDivision_LaysItOutOnce()
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. ONEMODEL.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT PRT ASSIGN TO "onemodel.prt".
            DATA DIVISION.
            FILE SECTION.
            FD PRT REPORT IS RPT.
            WORKING-STORAGE SECTION.
            01 ST PIC X VALUE "N".
               88 DONE VALUE "Y".
            LOCAL-STORAGE SECTION.
            01 LS.
               05 LN PIC 9(3) VALUE 7.
            REPORT SECTION.
            RD RPT.
            01 DTL TYPE DETAIL LINE PLUS 1.
               05 COLUMN 1 PIC X(3) VALUE "ABC".
            PROCEDURE DIVISION.
            MAIN.
                OPEN OUTPUT PRT
                INITIATE RPT
                GENERATE DTL
                TERMINATE RPT
                CLOSE PRT
                SET DONE TO TRUE
                INITIALIZE LS ALL TO VALUE
                STOP RUN.
            """;
        string srcPath = Path.Combine(TempDir, "onemodel.cob");
        File.WriteAllText(srcPath, source);
        var models = new List<PhysicalModel>();
        PhysicalModel.Observer.Value = models.Add;   // AsyncLocal: only this test's own compilation reports here
        try
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(srcPath, EditionInfo.Latest, Path.Combine(TempDir, "onemodel.dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(result.Success, $"compile failed: {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        }
        finally { PhysicalModel.Observer.Value = null; }

        Assert.Single(models);
    }

    /// <summary>Compile a chain of <paramref name="depth"/> nested variable-length groups and return how many groups the
    /// image codec classified.</summary>
    private int VarPartsBuildsAt(int depth)
    {
        var sb = new StringBuilder();
        sb.AppendLine("IDENTIFICATION DIVISION.");
        sb.AppendLine($"PROGRAM-ID. VDEEP{depth}.");
        sb.AppendLine("DATA DIVISION.");
        sb.AppendLine("WORKING-STORAGE SECTION.");
        sb.AppendLine("01 G1.");
        for (int i = 2; i <= depth; i++) sb.AppendLine($"{i:00} G{i}.");
        sb.AppendLine($"{depth + 1:00} LF PIC X DYNAMIC LENGTH.");
        sb.AppendLine("PROCEDURE DIVISION.");
        sb.AppendLine("MAIN. MOVE \"ABC\" TO LF DISPLAY G1. STOP RUN.");

        string srcPath = Path.Combine(TempDir, $"vdeep{depth}.cob");
        File.WriteAllText(srcPath, sb.ToString());

        var codecs = new List<GroupImageCodec>();
        GroupImageCodec.Observer.Value = codecs.Add;   // AsyncLocal: only this test's own compilation reports here
        try
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(srcPath, EditionInfo.Latest, Path.Combine(TempDir, $"vdeep{depth}.dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(result.Success, $"depth-{depth} compile failed: {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        }
        finally { GroupImageCodec.Observer.Value = null; }

        Assert.Single(codecs);   // one program, one DATA DIVISION codec
        return codecs[0].VarPartsBuilds;
    }

    /// <summary>Compile the CCVS shape (a leaf AND a subgroup at every level) at <paramref name="depth"/> and return
    /// how many physical-field lists the DATA DIVISION emitter built.</summary>
    private int ListBuildsAt(int depth)
    {
        var sb = new StringBuilder();
        sb.AppendLine("IDENTIFICATION DIVISION.");
        sb.AppendLine($"PROGRAM-ID. DEEP{depth}.");
        sb.AppendLine("DATA DIVISION.");
        sb.AppendLine("WORKING-STORAGE SECTION.");
        sb.AppendLine("01 G.");
        for (int i = 2; i < depth; i++)
        {
            sb.AppendLine($"{i:00} GP-{i} PIC 9.");   // a leaf AND a subgroup at every level (the CCVS shape)
            sb.AppendLine($"{i:00} GL-{i}.");          // nesting is by level number — no indentation required
        }
        sb.AppendLine($"{depth:00} LEAF PIC 9.");
        sb.AppendLine("PROCEDURE DIVISION.");
        sb.AppendLine("MAIN. DISPLAY \"OK\". STOP RUN.");

        string srcPath = Path.Combine(TempDir, $"deep{depth}.cob");
        File.WriteAllText(srcPath, sb.ToString());

        var models = new List<PhysicalModel>();
        PhysicalModel.Observer.Value = models.Add;   // AsyncLocal: only this test's own compilation reports here
        try
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(srcPath, EditionInfo.Latest, Path.Combine(TempDir, $"deep{depth}.dll"), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(result.Success, $"depth-{depth} compile failed: {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        }
        finally { PhysicalModel.Observer.Value = null; }

        Assert.Single(models);   // one program, one DATA DIVISION model
        return models[0].ListBuilds;
    }
}
