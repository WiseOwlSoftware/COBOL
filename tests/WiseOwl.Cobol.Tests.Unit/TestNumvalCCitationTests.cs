// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The rule a message about an argument of TEST-NUMVAL-C cites (kb/Work PB8152). §2023:15.94.3 AR1 and §2014:15.87.2 AR1 import the argument
/// rules of NUMVAL-C, so the citation names the import and the imported rule; §2002:15.76.2 imports nothing and states rules of its own (AR1 the
/// class of argument-1, AR2 the class of argument-2, AR3 locale-name-1), so the citation names them alone.
/// </summary>
public sealed class TestNumvalCCitationTests : WiseOwlCobolTestBase
{
    [Theory]
    [InlineData(2002, "I", "§2002:15.76.2 AR1/AR2")]
    [InlineData(2014, "I", "§2014:15.87.2 AR1 → §2014:15.63.2 AR1/AR2")]
    [InlineData(2023, "I", "§2023:15.94.3 AR1 → §2023:15.68.3 AR1/AR2")]
    [InlineData(2002, "A N\"E\"", "§2002:15.76.2 AR2")]
    [InlineData(2002, "A LOCALE NOSUCH", "§2002:15.76.2 AR3")]
    [InlineData(2014, "A LOCALE NOSUCH", "§2014:15.87.2 AR1 → §2014:15.63.2")]
    [InlineData(2023, "A LOCALE NOSUCH", "§2023:15.94.3 AR1 → §2023:15.68.3 AR5a")]
    public void ARefusedArgument_CitesTheRulesOfTheFunctionAtItsEdition(int year, string arguments, string citation)
    {
        var result = Compile($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TNCITE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 A PIC X(5) VALUE "12.50".
            01 I PIC 9(4) BINARY VALUE 5.
            01 N PIC 99.
            PROCEDURE DIVISION.
            MAIN-PARA.
                COMPUTE N = FUNCTION TEST-NUMVAL-C({arguments})
                STOP RUN.

            """, year);
        var error = Assert.Single(result.Diagnostics.Errors());
        Assert.Contains(citation, error.ToString(), StringComparison.Ordinal);
        if (year == 2002) Assert.DoesNotContain("15.55.2", error.Message, StringComparison.Ordinal);
    }

    /// <summary>The one currency string of the compilation unit is NUMVAL-C's rule alone in 2002 (§2002:15.55.2 AR4), which reaches
    /// TEST-NUMVAL-C through its returned-value rule.</summary>
    [Fact]
    public void ARuleThe2002TextStatesForNumvalCAlone_IsCitedThroughTheReturnedValueRule()
        => Assert.Equal("§2002:15.76.3 RV1a → §2002:15.55.2 AR4",
            IntrinsicCitations.Clause(EditionInfo.Of(2002), IntrinsicFunction.TestNumvalC, "§2023:15.94.3 AR1 → §2023:15.68.3 AR3"));

    private CompilerDriver.Result Compile(string source, int year)
    {
        string path = Path.Combine(TempDir, "probe.cob");
        File.WriteAllText(path, source);
        return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(year), Path.Combine(TempDir, "probe.dll"),
            CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
    }
}
