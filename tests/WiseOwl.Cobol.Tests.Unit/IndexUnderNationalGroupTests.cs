// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// An item of USAGE INDEX under a GROUP-USAGE NATIONAL group breaks one part of §2023:13.18.29.3 SR3, "All elementary items subordinate to the
/// subject of the entry shall be explicitly or implicitly described as usage national", and that is the one message (COBOL1927). The part on signed numeric items and the SIGN clause is not about it: an
/// index data item has no SIGN clause to write (§2023:13.18.52.3 SR2). The conformance suite's refusal file asserts a diagnostic is reported but
/// cannot assert another is not, so this is the test of the absence.
/// </summary>
public sealed class IndexUnderNationalGroupTests : WiseOwlCobolTestBase
{
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnIndexItem_IsRefusedForItsUsageAlone(int edition)
    {
        string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. INDEXNG.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 G GROUP-USAGE NATIONAL.
               05 A PIC N(2).
               05 I USAGE INDEX.
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN.
            """;
        string srcPath = Path.Combine(TempDir, $"indexng{edition}.cob");
        File.WriteAllText(srcPath, source);
        var compiled = CompilerDriver.Compile(new CompilerDriver.Options(
            srcPath, EditionInfo.Of(edition), Path.ChangeExtension(srcPath, ".dll"), SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
        Assert.False(compiled.Success);
        Assert.Equal("COBOL1927", Assert.Single(compiled.Diagnostics.Errors()).Code);
    }
}
