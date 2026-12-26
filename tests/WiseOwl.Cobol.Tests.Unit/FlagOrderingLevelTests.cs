// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// STANDARD-COMPARE's ordering level is argument-4 whether or not ordering-name-1 is written before it (§2002:15.69; kb/Work PB8153), so
/// <c>&gt;&gt;FLAG-NATIVE-ARITHMETIC</c> flags a level of a native usage in both forms (§2002:7.2.12.3 GR2).
/// </summary>
public sealed class FlagOrderingLevelTests : WiseOwlCobolTestBase
{
    [Theory]
    [InlineData("F G ORD-T B", true)]
    [InlineData("F G B", true)]
    [InlineData("F G B + 1", true)]
    [InlineData("F G D", false)]      // no operand of a native usage
    [InlineData("F G ORD-T", false)]  // an ordering-name is no operand of arithmetic
    [InlineData("F G", false)]
    public void ANativeLevel_IsFlaggedWithAndWithoutTheOrderingName(string arguments, bool flagged)
    {
        foreach (int year in new[] { 2002, 2014 })
        {
            var result = Compile($"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. FLAGLVL.
                OPTIONS.
                    ARITHMETIC IS STANDARD.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                SPECIAL-NAMES.
                    ORDER TABLE ORD-T IS "ISO 14651_2020_TABLE1".
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 B USAGE BINARY-LONG VALUE 1.
                01 D PIC 9 VALUE 1.
                01 F PIC X(3) VALUE "abc".
                01 G PIC X(3) VALUE "ABD".
                PROCEDURE DIVISION.
                MAIN-PARA.
                >>FLAG-NATIVE-ARITHMETIC ON
                    DISPLAY FUNCTION STANDARD-COMPARE({arguments})
                    STOP RUN.

                """, year);
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            Assert.Equal(flagged ? 1 : 0, result.Diagnostics.Warnings().Count(w => w.Code == "COBOL7391"));
        }
    }

    /// <summary>The position of the general format an argument is asked at: the ordering-name's own with all four written, argument-4's where
    /// fewer are.</summary>
    [Theory]
    [InlineData(2, 4, false)]
    [InlineData(3, 4, true)]
    [InlineData(2, 3, true)]
    public void AWrittenArgument_IsAskedAtItsPositionOfTheFormat(int written, int count, bool arithmetic)
    {
        Assert.True(IntrinsicCatalog.TryGet("STANDARD-COMPARE", out var function));
        Assert.Equal(arithmetic, IntrinsicArgumentRules.FlagsAsArithmetic(function.Id, written, count));
    }

    private CompilerDriver.Result Compile(string source, int year)
    {
        string path = Path.Combine(TempDir, "probe.cob");
        File.WriteAllText(path, source);
        return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(year), Path.Combine(TempDir, "probe.dll"),
            CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
    }
}
