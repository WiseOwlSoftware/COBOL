// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE PHASE LIST OF <c>cobol --timings</c> IS PINNED. The phases, and that every bind pass the pipeline declares is spanned
/// exactly where it runs, are asserted structurally; no wall-clock value is asserted anywhere.
/// </summary>
public sealed class PhaseTimingsTests : WiseOwlCobolTestBase
{
    [Fact]
    public void ThePhaseList_IsPinned() =>
        Assert.Equal(
            ["Preprocess", "LexParse", "Bind", "Validate", "Lower", "PrintCSharp", "RoslynCompile", "RoslynEmit", "PrintIl", "WriteIl", "Write", "Listing"],
            Enum.GetNames<CompilePhase>());

    /// <summary>A compile spans every phase its back end runs, and no other: the C# back end prints C# and runs Roslyn, a CIL back end
    /// prints and writes IL; neither asked for a listing.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void AFullCompile_SpansEveryPhaseOfItsBackEnd_AndEveryDeclaredBindPass(string backend)
    {
        string src = Path.Combine(TempDir, "pb6810.cob");
        File.WriteAllText(src, """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB6810.
            PROCEDURE DIVISION.
            MAIN.
                DISPLAY "X".
                STOP RUN.
            """);
        CodeGenBackend codegen = backend switch { "csharp" => new RoslynBackend(), "cecil" => new CecilBackend(), _ => new SrmBackend() };
        CompilePhase[] notRun = backend == "csharp"
            ? [CompilePhase.PrintIl, CompilePhase.WriteIl, CompilePhase.Listing]
            : [CompilePhase.PrintCSharp, CompilePhase.RoslynCompile, CompilePhase.RoslynEmit, CompilePhase.Listing];
        var timings = PhaseTimings.Start();
        try
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.ChangeExtension(src, ".dll"), SourceFormat: InitialReferenceFormat.Free), codegen);
            Assert.True(result.Success, string.Join("; ", result.Diagnostics.Errors()));
        }
        finally { timings.Stop(); }

        Assert.Equal(Enum.GetValues<CompilePhase>().Except(notRun), timings.RecordedPhases);
        // Every pass of both manifests was spanned: a new pass is covered by the runner's span with no edit here.
        string[] declared = [.. BindPipeline.Build(program: null!).Select(p => p.Name), .. CompilationGroupBinder.GroupTail.Select(p => p.Name)];
        Assert.Subset(timings.PassNames.ToHashSet(), declared.ToHashSet());
        Assert.Contains("Preprocess", timings.Render());
    }

    [Fact]
    public void WithNoRecording_ASpanIsEmpty()
    {
        Assert.False(PhaseTimings.Active);
        using var span = PhaseTimings.Begin(CompilePhase.Bind);
        using var pass = PhaseTimings.BeginPass("x");
        Assert.False(PhaseTimings.Active);
    }
}
