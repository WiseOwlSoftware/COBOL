// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using WiseOwl.Cobol.Backend.Cil.Printing;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Unit.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ A COBOL PROGRAM'S EMIT TREE, PRINTED AS IL: a program of the pilot's constructs (elementary DISPLAY data, MOVE, DISPLAY, STOP RUN) lowers
/// to a module of nodes only, which <see cref="Admission"/> admits because the pilot's families are Converted (kb/Work PB6939), and
/// <see cref="IlPrinter"/> prints for each IL writer: the image verifies, runs, and writes what the Roslyn image of the same program writes. The DISPLAY after STOP RUN is
/// no IL (C# compiles no unreachable statement).
/// </summary>
public sealed class IlPrinterProgramTests : WiseOwlCobolTestBase
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PILOT.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 9(4) VALUE 12.
               01 B PIC S9(20).
               01 C PIC X(5) VALUE "ABC".
               PROCEDURE DIVISION.
               P1.
                   MOVE 5 TO A.
                   MOVE A TO B.
                   MOVE "XY" TO C.
                   DISPLAY "HELLO " A " " B " [" C "]".
                   STOP RUN.
                   DISPLAY "NOT REACHED".
        """;

    [Fact]
    public void ThePilotProgram_IsNodesOnly_TakenByAnExplicitBackEnd_AndByAutoOnceEveryFamilyIsLowered()
    {
        EmitModule module = EmitTreeLoweringTests.Lowered(Source, 2023);
        Assert.Empty(EmitTreeChecker.Check(module));
        AdmissionResult explicitly = Admission.Decide(module, AdmissionPolicy.Explicit);
        Assert.True(explicitly.Admitted, string.Join("\n", explicitly.Reasons));
        // auto declines while a family its nodes come from is not Lowered, naming a construct family, and takes it once every family is
        EmitFamilyStatuses none = EmitFamilies.All.Aggregate(EmitFamilyStatuses.Current, static (t, row) => t.With(row.Family, EmitFamilyStatus.Converted));
        AdmissionResult before = Admission.Decide(module, AdmissionPolicy.Auto, none);
        Assert.False(before.Admitted);
        Assert.All(before.Reasons, r => Assert.True(r.Family is >= EmitFamily.ProgramShell and <= EmitFamily.NumericExpressions, r.Text));
        EmitFamilyStatuses all = EmitFamilies.All.Aggregate(EmitFamilyStatuses.Current, static (t, row) => t.With(row.Family, EmitFamilyStatus.Lowered));
        AdmissionResult after = Admission.Decide(module, AdmissionPolicy.Auto, all);
        Assert.True(after.Admitted, string.Join("\n", after.Reasons));
    }

    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void ThePrintedProgram_Verifies_Runs_AndWritesWhatTheRoslynImageWrites(string writer)
    {
        var (roslynOk, expected, roslynDetail) = CompileAndRun(Source, 2023);
        Assert.True(roslynOk, roslynDetail);
        Assert.Equal("HELLO 0005 +00000000000000000005 [XY   ]", expected);

        string dir = Path.Combine(TempDir, writer);
        Directory.CreateDirectory(dir);
        string dll = Path.Combine(dir, "PILOT.dll");
        EmitModule module = EmitTreeLoweringTests.Lowered(Source, 2023);
        Emitted emitted = Emitted.Write(Writers.Of(writer), IlPrinter.Print(module, new BackendOptions(dll, "PILOT", EditionInfo.Of(2023), EmitPdb: false)));
        Assert.Empty(IlVerifier.Unexpected(IlVerifier.Verify(emitted.Pe)));
        Assert.DoesNotContain("NOT REACHED", emitted.View, StringComparison.Ordinal);
        File.WriteAllBytes(dll, emitted.Pe);
        AssemblyPackager.Package(dll, library: false);
        var (ok, stdout, detail) = RunAssembly(dll);
        Assert.True(ok, detail);
        Assert.Equal(expected, stdout);
    }

    /// <summary>The printer's sequence points (DESIGN-listing section 6.9; the plan's section 2.2): with a PDB, each reachable
    /// statement of the pilot (its <c>StatementScope</c>) has exactly one visible point, at its own source line, and nothing else is visible. The lines are the
    /// statements' lines in <see cref="Source"/> (MOVE, MOVE, MOVE, DISPLAY, STOP RUN: lines 10 to 14); the DISPLAY after STOP RUN prints no IL and so
    /// no point. A printer whose <c>Visit(StatementScope)</c> stops marking its point leaves this list empty.</summary>
    [Theory]
    [MemberData(nameof(Writers.Names), MemberType = typeof(Writers))]
    public void ThePrintedProgramsPdb_HasOneVisiblePointPerReachableStatement_AtItsLine(string writer)
    {
        string dir = Path.Combine(TempDir, writer + "-pdb");
        Directory.CreateDirectory(dir);
        EmitModule module = EmitTreeLoweringTests.Lowered(Source, 2023);
        Emitted emitted = Emitted.Write(Writers.Of(writer), IlPrinter.Print(module, new BackendOptions(Path.Combine(dir, "PILOT.dll"), "PILOT", EditionInfo.Of(2023), EmitPdb: true)));
        Assert.NotEmpty(emitted.Pdb);
        using var provider = MetadataReaderProvider.FromPortablePdbStream(new MemoryStream(emitted.Pdb));
        MetadataReader md = provider.GetMetadataReader();
        var visible = new List<(string Document, int Line, int Column, int EndLine, int EndColumn)>();
        foreach (MethodDebugInformationHandle h in md.MethodDebugInformation)
            foreach (SequencePoint point in md.GetMethodDebugInformation(h).GetSequencePoints())
                if (!point.IsHidden)
                    visible.Add((md.GetString(md.GetDocument(point.Document).Name), point.StartLine, point.StartColumn, point.EndLine, point.EndColumn));
        Assert.Equal([10, 11, 12, 13, 14], visible.Select(p => p.Line).Order());
        Assert.Single(visible.Select(p => p.Document).Distinct());   // one source document (the test's bind names it as EditionContext.SourceFile leaves it)
        // each point spans its own statement on its own line, the period excluded or not, never a zero-width point
        Assert.All(visible, p => Assert.True(p.EndLine == p.Line && p.EndColumn > p.Column, $"line {p.Line}: ({p.Column})-({p.EndLine},{p.EndColumn})"));
    }
}
