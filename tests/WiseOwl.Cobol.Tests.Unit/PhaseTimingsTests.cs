// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE PHASE LIST OF <c>cobol --timings</c> IS PINNED (kb/Work PB6810). The phases, and that every bind pass the pipeline declares is spanned
/// exactly where it runs, are asserted structurally; no wall-clock value is asserted anywhere.
/// </summary>
public sealed class PhaseTimingsTests : WiseOwlCobolTestBase
{
    [Fact]
    public void ThePhaseList_IsPinned() =>
        Assert.Equal(
            ["Preprocess", "LexParse", "Bind", "Validate", "Lower", "PrintCSharp", "RoslynCompile", "RoslynEmit", "Write", "Listing"],
            Enum.GetNames<CompilePhase>());

    [Fact]
    public void AFullCompile_SpansEveryPhaseAndEveryDeclaredBindPass()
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
        var timings = PhaseTimings.Start();
        try
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.ChangeExtension(src, ".dll"), SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
            Assert.True(result.Success, string.Join("; ", result.Errors));
        }
        finally { timings.Stop(); }

        // Every phase but Listing (no listing was asked) recorded a span.
        Assert.Equal(Enum.GetValues<CompilePhase>().Where(p => p != CompilePhase.Listing), timings.RecordedPhases);
        // Every pass of both manifests was spanned: a new pass is covered by the runner's span with no edit here.
        string[] declared = [.. BindPipeline.Build(program: null!).Select(p => p.Name), .. BindPipeline.GroupTail().Select(p => p.Name)];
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
