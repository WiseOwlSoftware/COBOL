// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>⛔ A RUN-TIME MESSAGE CITES THE RULE OF THE EDITION THE PROGRAM WAS COMPILED UNDER (kb/Work PB6712, PB4950's decision). The run
/// time has no edition, so a CALL site that can fail hands the message its citation (<c>notFoundRule</c>): COBOL-85 cites
/// §1985:X.5.2.4 GR3, "the program specified by the CALL statement cannot be made available for execution at that time"; COBOL-2002
/// and COBOL-2014 cite the paragraph of their CALL GR3 that sets EC-PROGRAM-NOT-FOUND (§2002:14.8.4.3 GR3, §2014:14.9.4.3 GR3), and
/// COBOL-2023 §2023:14.9.4.4 GR3b, each with the exception name. The conformance suite's <c>EditionCitationNet</c> reads
/// compile-time diagnostics only; this is the net under this one run-time message, and
/// <c>RuntimeMessageEditionRatchetDriftTests</c> counts every other run-time message that still cites §2023 alone.</summary>
public sealed class RunTimeMessageEditionCitationTests
{
    private const string Source = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6712NF.
        PROCEDURE DIVISION.
        MAIN-PARA.
            CALL "PB6712NOSUCH".
            STOP RUN.
        """;

    [Fact]
    public void AProgramNotFound_At85_CitesTheCallStatementRuleOf1985()
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(85).CompileAndRunExit(Source);
        Assert.NotEqual(0, exit);
        Assert.Contains("program not found in the run unit (§1985:X.5.2.4 GR3)", stderr, StringComparison.Ordinal);
        Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
    }

    [Theory]
    [InlineData(2002, "(ISO §2002:14.8.4.3 GR3 — EC-PROGRAM-NOT-FOUND)")]
    [InlineData(2014, "(ISO §2014:14.9.4.3 GR3 — EC-PROGRAM-NOT-FOUND)")]
    public void AProgramNotFound_At2002And2014_CitesTheirOwnCallRule(int edition, string expected)
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(Source);
        Assert.NotEqual(0, exit);
        Assert.Contains(expected, stderr, StringComparison.Ordinal);
        Assert.DoesNotContain("§2023", stderr, StringComparison.Ordinal);
    }

    [Fact]
    public void AProgramNotFound_At2023_CitesTheEcRule()
    {
        var (exit, _, stderr) = new WiseOwlCobolCompiler(2023).CompileAndRunExit(Source);
        Assert.NotEqual(0, exit);
        Assert.Contains("(ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND)", stderr, StringComparison.Ordinal);
    }
}
