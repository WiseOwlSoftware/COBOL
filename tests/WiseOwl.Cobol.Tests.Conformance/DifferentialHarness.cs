// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The conformance harness's smoke: the greenfield compiler driver compiles a trivial program through the
/// compiled-program cache. The NIST corpus runs in <see cref="NistDifferentialTestsBase{TSlot}"/> against
/// <c>tests/nist/valid/*.txt</c>, and the differential cases in the <c>*DifferentialTests</c> classes against
/// <c>tests/differential/</c> (<see cref="DifferentialGolden"/>).
/// </summary>
public sealed class DifferentialHarness
{
    [Fact]
    public void Scaffold_NewCompilerCompilesATrivialProgram()
    {
        string tempDir = ScratchDirectory.Create("WiseOwlCobol_Conf_");
        try
        {
            string src = Path.Combine(tempDir, "p.cob");
            File.WriteAllText(src,
                "IDENTIFICATION DIVISION.\nPROGRAM-ID. P.\nPROCEDURE DIVISION.\nMAIN.\n    DISPLAY \"OK\".\n    STOP RUN.\n");
            var result = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Latest, Path.Combine(tempDir, "p.dll"), SourceFormat: TestSourceFormat.Inline));
            Assert.True(result.Success, $"{result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");
        }
        finally
        {
            ScratchDirectory.Remove(tempDir);
        }
    }
}
