// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ EVERY SUCCESSFUL COMPILE THROUGH <see cref="CompiledProgramCache"/> HAS A <c>.g.cs</c> (kb/Work PB6838 plan section 6, F4; PB6855). The tests that read the generated C# (103 references in 56
/// files) keep working with no change because under <c>auto</c> and <c>csharp</c> the C# printer always writes it. The file is there after a compile that missed the store, after one that hit it,
/// and for each of the two back ends that print C#: the path the result names exists and holds the program's C#.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class GeneratedCsAlwaysPrintedDriftTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("pb6855-gcs");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. PB6855GCS.
               PROCEDURE DIVISION.
                   DISPLAY "G"
                   STOP RUN.
        """;

    [Theory]
    [InlineData(BackendId.Auto)]
    [InlineData(BackendId.CSharp)]
    public void ACompileThatMissedAndACompileThatHit_BothLeaveTheGeneratedSource(BackendId backend)
    {
        string src = Path.Combine(_dir, "prog.cob");
        File.WriteAllText(src, Source);
        string store = Path.Combine(_dir, "store");
        foreach (bool expectHit in new[] { false, true })
        {
            string run = Path.Combine(_dir, expectHit ? "hit" : "miss");
            var options = new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(run, "prog.dll"));
            var (result, hit) = CompiledProgramCache.CompileThrough(options, store, backend);
            Assert.True(result.Success, string.Join("\n", result.Errors));
            Assert.Equal(expectHit, hit);
            string cs = Path.ChangeExtension(result.OutputDll, ".g.cs");
            Assert.True(File.Exists(cs), $"{BackendNames.Of(backend)}, {(hit ? "a hit" : "a miss")}: no {cs}");
            Assert.Equal(result.GeneratedCsPath, cs);
            Assert.Contains("PB6855GCS", File.ReadAllText(cs), StringComparison.Ordinal);
        }
    }
}
