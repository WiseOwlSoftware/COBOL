// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// THE DIFFERENTIAL OVER A LOWERED MODULE (kb/Work PB6834 package P3): the hand-built fixtures cover the seam's features,
/// and this covers what the lowering really builds. One COBOL program is compiled by the compiler with each CIL back end
/// (<see cref="SrmBackend"/>, <see cref="CecilBackend"/>; the lowering is deterministic, so both write one module); the
/// two assemblies and PDBs decode to one view, and each program runs to the output the ISO rules give.
/// </summary>
public sealed class CilLoweredDifferentialTests : WiseOwlCobolTestBase
{
    // A = 40; B = 2; A = B (§2023:14.9.25.4 GR6, an elementary numeric move; §2023:14.6.8.2 GR4, aligned by decimal point with zero fill, so A holds 2). DISPLAY of an unsigned integer DISPLAY item writes its
    // digit characters (§2023:14.9.11.4 GR1, DOC-A.1-56), all three of PIC 9(3): "002".
    private const string Program = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. LOWERED.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC 9(3) VALUE 40.
               01 B PIC 9(3).
               PROCEDURE DIVISION.
                   DISPLAY "SUM".
                   MOVE 2 TO B.
                   MOVE B TO A.
                   DISPLAY A.
                   STOP RUN.
        """;

    private (string Dll, string Pdb) Compile(CodeGenBackend backend, string name)
    {
        string dir = Path.Combine(TempDir, name);
        Directory.CreateDirectory(dir);
        string source = Path.Combine(dir, "lowered.cob"), dll = Path.Combine(dir, "lowered.dll");
        File.WriteAllText(source, Program);
        CompilerDriver.Result result = CompilerDriver.Compile(
            new CompilerDriver.Options(source, EditionInfo.Of(2023), dll, SourceFormat: TestSourceFormat.Inline), backend);
        Assert.True(result.Success, $"{name}: {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        return (dll, Path.ChangeExtension(dll, ".pdb"));
    }

    /// <summary>The two writers' outputs of the lowered program decode to one view, and each runs.</summary>
    [Fact]
    public void ALoweredProgram_DecodesToOneViewAndRuns()
    {
        var (srmDll, srmPdb) = Compile(new SrmBackend(), "srm");
        var (cecilDll, cecilPdb) = Compile(new CecilBackend(), "cecil");
        string srm = IlDecodedView.Decode(File.ReadAllBytes(srmDll), File.Exists(srmPdb) ? File.ReadAllBytes(srmPdb) : null);
        string cecil = IlDecodedView.Decode(File.ReadAllBytes(cecilDll), File.Exists(cecilPdb) ? File.ReadAllBytes(cecilPdb) : null);
        Assert.True(srm == cecil, $"the lowered program: the writers disagree\n{IlDecodedView.Difference(srm, cecil)}");
        Assert.Empty(IlDecodedView.SortedTableViolations(File.ReadAllBytes(srmDll)));
        Assert.Empty(IlDecodedView.SortedTableViolations(File.ReadAllBytes(cecilDll)));

        foreach (string dll in (string[])[srmDll, cecilDll])
        {
            var (ok, stdout, detail) = RunAssembly(dll);
            Assert.True(ok, $"{dll}: {detail}");
            Assert.Equal("SUM\n002", stdout.ReplaceLineEndings("\n"));
        }
    }
}
