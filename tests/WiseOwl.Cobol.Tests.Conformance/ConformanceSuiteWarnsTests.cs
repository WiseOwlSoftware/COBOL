// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The WARNING pin of a conformance test (<c>wiseowl/diagnostics/</c>'s <c>warn-at</c>, carried as <see cref="SuiteTest.Warns"/>;
/// DESIGN-conformance-suite.md §4, §9): a program Wise Owl compiles and warns of is judged by its verdict AND by the
/// warning. The five flagged tests of the 1985 declaratives rows exercise the flagged arm of <see cref="ConformanceSuiteRunner.Judge"/>;
/// the PLANTED tests here exercise the accepted arm, which no suite test reaches, and each assertion fails when the check is missing.
/// </summary>
public sealed class ConformanceSuiteWarnsTests
{
    private const string Edition = "85";

    /// <summary>A program whose declarative section PERFORMs a nondeclarative paragraph (§1985:VII.4.6.4 GR2): Wise Owl compiles it with
    /// warning COBOL2375 and runs it (the declarative never runs: the file is never opened).</summary>
    private const string ViolatingProgram = """
              *> a test's description stands before the header
               IDENTIFICATION DIVISION.
               PROGRAM-ID. WARNEDP.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT F ASSIGN TO "warnedp.dat" FILE STATUS IS ST.
               DATA DIVISION.
               FILE SECTION.
               FD  F.
               01  R PIC X.
               WORKING-STORAGE SECTION.
               01  ST PIC XX.
               PROCEDURE DIVISION.
               DECLARATIVES.
               ERR SECTION.
                   USE AFTER STANDARD ERROR PROCEDURE ON F.
               ERR-1.
                   PERFORM P-1.
               END DECLARATIVES.
               MAIN-1 SECTION.
               P-1.
                   DISPLAY "ok".
                   STOP RUN.
        """;

    private static SuiteResult Judge(string source, string? warns, string edition = Edition, params string[] nonstandard)
    {
        string dir = ScratchDirectory.Create("warns");
        try
        {
            const string id = "planted";
            File.WriteAllText(Path.Combine(dir, id + ".cob"), source + "\n", new UTF8Encoding(false));
            File.WriteAllText(Path.Combine(dir, id + ".out"), "ok\n", new UTF8Encoding(false));
            var test = new SuiteTest(id, "planted", Path.Combine(dir, id + ".cob"), "fixed", [], [], [], "accept", [],
                new Dictionary<string, string> { [""] = Path.Combine(dir, id + ".out") }, [], null, false,
                new Dictionary<string, string>(), null, null, Warns: warns, Nonstandard: nonstandard);
            return ConformanceSuiteRunner.Judge(edition, test);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void AnAcceptedTest_ThatPinsTheWarningWiseOwlReports_Passes()
    {
        SuiteResult result = Judge(ViolatingProgram, "COBOL2375");
        Assert.True(result.Verdict == ConformanceSuiteRunner.Pass, $"{result.Verdict}: {result.Reason}");
    }

    [Fact]
    public void AnAcceptedTest_ThatPinsAWarningWiseOwlDoesNotReport_Fails()
    {
        SuiteResult result = Judge(ViolatingProgram, "COBOL9999");
        Assert.True(result.Verdict == ConformanceSuiteRunner.Fail && result.Reason.Contains("reports no warning COBOL9999"),
            $"{result.Verdict}: {result.Reason}");
    }

    [Fact]
    public void AnAcceptedTest_ThatPinsNoWarning_IsJudgedByItsOutputAlone()
    {
        SuiteResult result = Judge(ViolatingProgram, null);
        Assert.True(result.Verdict == ConformanceSuiteRunner.Pass, $"{result.Verdict}: {result.Reason}");
    }

    /// <summary>A program accepted without an option that <c>--strict</c> refuses twice: a literal with no space after it, and USAGE COMP-3.</summary>
    private const string NonstandardProgram = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NONSTDP.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  N PIC 9 USAGE COMP-3 VALUE 1.
               PROCEDURE DIVISION.
               MAIN-1.
                   IF N = 1 DISPLAY"ok".
                   STOP RUN.
        """;

    /// <summary>The uses of an accepted test that the standard does not have (<c>wiseowl/nonstandard/</c>) are the ones the compiler finds: one more or one fewer
    /// fails, though the program compiled and printed what it should.</summary>
    [Theory]
    [InlineData("", "--strict would refuse it for separator-space-at-literal, usage-comp-3")]
    [InlineData("usage-comp-3", "--strict would refuse it for separator-space-at-literal")]
    [InlineData("separator-space-at-literal,usage-comp-3", null)]
    [InlineData("separator-space-at-literal,usage-comp-3,usage-comp-5", "names the nonstandard use usage-comp-5")]
    public void AnAcceptedTest_NamesEachUseTheStandardDoesNotHave(string named, string? failure)
    {
        SuiteResult result = Judge(NonstandardProgram, null, "2023", named.Split(',', StringSplitOptions.RemoveEmptyEntries));
        Assert.True(failure is null ? result.Verdict == ConformanceSuiteRunner.Pass : result.Verdict == ConformanceSuiteRunner.Fail && result.Reason.Contains(failure),
            $"{result.Verdict}: {result.Reason}");
    }
}
