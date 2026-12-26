// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>A report-section name meets the ONE §2023:8.4.2.2.3 SR1 verdict ("For each non unique user-defined name
/// that is explicitly referenced, uniqueness shall be established through a sequence of qualifiers that precludes any ambiguity of
/// reference"), <c>ReferenceUniqueness.UniqueOrReportAmbiguous</c>, as a data-name does: its disposition and its rule are the verdict's. The
/// strict refusals keep each class's own code (COBOL1920 for a report group, COBOL2145 for a sum counter, COBOL2730 for a SUM
/// clause's data-name-1) and are pinned by the goldens <c>pb365-report-group-ambiguous</c>, <c>pb882-sum-counter-ambiguous</c> and
/// <c>pb3232-sum-counter-beside-data-item</c>; this class pins what the goldens cannot state, the <c>--permissive</c> disposition
/// (an implementor's option, never the standard's: a warning and the first-declared candidate, as two WORKING-STORAGE items of one
/// spelling already got), and the rolled-addend refusal, which had no test.</summary>
public sealed class ReportNameAmbiguityVerdictTests
{
    private static string Program(string id, string workingStorage, string report, string procedure) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT RPT-FILE ASSIGN TO {id}R.
        DATA DIVISION.
        FILE SECTION.
        FD  RPT-FILE
            REPORTS ARE R1 R2.
        WORKING-STORAGE SECTION.
        01  AMT PIC 9(3) VALUE 5.
        01  AMT2 PIC 9(3) VALUE 9.
        {workingStorage}
        REPORT SECTION.
        RD  R1 CONTROL IS FINAL PAGE LIMIT 60.
        01  DET TYPE IS DETAIL LINE PLUS 1.
            05  COLUMN 1 PIC 9(3) SOURCE AMT.
        {report}
        RD  R2 PAGE LIMIT 60.
        01  DET2 TYPE IS DETAIL LINE PLUS 1.
            05  COLUMN 1 PIC 9(3) SOURCE AMT.
        PROCEDURE DIVISION.
            OPEN OUTPUT RPT-FILE
            INITIATE R1 R2
            {procedure}
            TERMINATE R1 R2
            CLOSE RPT-FILE
            STOP RUN.
        """;

    private static IReadOnlyList<string> Codes(IEnumerable<Diagnostic> diagnostics) =>
        diagnostics.SelectMany(d => Regex.Matches(d.ToString(), "COBOL[0-9]{4}").Select(m => m.Value)).ToList();

    /// <summary>The diagnostics carry exactly one code, <paramref name="code"/>, however many times it is reported.</summary>
    private static void AssertCodes(string code, IReadOnlyList<Diagnostic> diagnostics) =>
        Assert.True(Codes(diagnostics).Distinct().SequenceEqual([code]),
            $"expected only {code}; got:\n{string.Join("\n", diagnostics.Select(d => d.ToString()).DefaultIfEmpty("(none)"))}");

    /// <summary>GENERATE of a group two RDs describe: refused at every edition without the option; under it, the verdict's warning
    /// and the first report's group (R1's DET, declared first), so the program runs and R1's DET is generated.</summary>
    [Fact]
    public void Permissive_GenerateOfAGroupTwoReportsDescribe_WarnsAndTakesTheFirstReportsGroup()
    {
        string source = Program("PB6302A", "", "", "GENERATE DET").Replace("DET2 TYPE", "DET TYPE");
        var (strictOk, strictErrors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(strictOk);
        AssertCodes("COBOL1920", strictErrors);
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, 2023, permissive: true);
        Assert.True(ok, string.Join("\n", errors));
        AssertCodes("COBOL1920", warnings);
        EditionHarness.AssertHasDiagnostic(warnings, "--permissive resolves to the first declaration");
        EditionHarness.AssertHasDiagnostic(warnings, "e.g. 'DET OF R1'");
    }

    /// <summary>Two SUM entries of one control footing named TOT (§2023:13.18.54.4 GR1 gives each entry its own counter): under
    /// --permissive the unqualified reference is the FIRST entry's counter, which sums AMT (5), not the second's, which sums AMT2
    /// (9). The counter is signed (GR1: "The sum counter is signed").</summary>
    [Fact]
    public void Permissive_TwoSumCountersOfOneName_WarnAndReadTheFirstDeclaredCounter()
    {
        string source = Program("PB6302B", "",
            "01  CFT TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.\n    05  TOT COLUMN 1 PIC 9(5) SUM AMT.\n    05  TOT COLUMN 10 PIC 9(5) SUM AMT2.",
            "GENERATE DET\n    DISPLAY TOT");
        var (strictOk, strictErrors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(strictOk);
        AssertCodes("COBOL2145", strictErrors);
        var (okc, errors, warnings) = EditionHarness.CompileFull(source, 2023, permissive: true);
        Assert.True(okc, string.Join("\n", errors));
        AssertCodes("COBOL2145", warnings);
        var (ok, stdout, detail) = EditionHarness.CompileAndRun(source, 2023, permissive: true);
        Assert.True(ok, detail);
        Assert.Equal("+00005", stdout.Trim());
    }

    /// <summary>A WORKING-STORAGE TOT beside a SUM entry TOT of the same program: the first declaration is the data item (the report
    /// section follows the working-storage section), so under --permissive the reference is the data item's, with the ONE warning
    /// the ordinary lookup gives a data-name it resolves so (COBOL1639) — no error beside it.</summary>
    [Fact]
    public void Permissive_SumCounterBesideADataItem_IsTheDataItem_WithOneWarning()
    {
        string source = Program("PB6302C", "01  WS.\n    05  TOT PIC 9(4) VALUE 7.",
            "01  CFT TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.\n    05  TOT COLUMN 1 PIC 9(5) SUM AMT.",
            "GENERATE DET\n    DISPLAY TOT");
        var (strictOk, strictErrors, _) = EditionHarness.CompileFull(source, 2023);
        Assert.False(strictOk);
        AssertCodes("COBOL2145", strictErrors);
        var (okc, errors, warnings) = EditionHarness.CompileFull(source, 2023, permissive: true);
        Assert.True(okc, string.Join("\n", errors));
        AssertCodes("COBOL1639", warnings);
        var (ok, stdout, detail) = EditionHarness.CompileAndRun(source, 2023, permissive: true);
        Assert.True(ok, detail);
        Assert.Equal("0007", stdout.Trim());
    }

    /// <summary>A SUM clause's data-name-1 that two report entries carry (§2023:13.18.54.3 SR4 names an entry of the report section;
    /// §2023:8.4.2.2.3 SR1 requires the reference to be unique): COBOL2730 through the one verdict, citing the edition's own rule —
    /// the 2023 text at 2023, the COBOL-85 text at 85.</summary>
    [Theory]
    [InlineData(2023, "§2023:8.4.2.2.3 SR1")]
    [InlineData(85, "§1985:IV.4.3.8.1 SR3")]
    public void RolledAddendTwoEntriesCarry_IsRefusedByTheOneVerdict_CitingTheEditionsRule(int edition, string rule)
    {
        string source = Program("PB6302D", "",
            "01  CFT TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.\n    05  T COLUMN 1 PIC 9(5) SUM AMT.\n"
            + "    05  T COLUMN 10 PIC 9(5) SUM AMT.\n    05  COLUMN 20 PIC 9(6) SUM T.",
            "GENERATE DET");
        var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok);
        Assert.True(Codes(errors).Contains("COBOL2730"), string.Join("\n", errors));
        EditionHarness.AssertHasDiagnostic(errors, "does not uniquely identify an entry of the report section");
        EditionHarness.AssertHasDiagnostic(errors, rule);
    }

    /// <summary>The same option for a data-name the LENGTH OF phrase of a constant entry names twice: the warning cites the
    /// qualification rule of the edition in force (kb/Work PB7726).</summary>
    [Theory]
    [InlineData(2002, "ISO §2002:8.4.1.1 requires qualification")]
    [InlineData(2014, "ISO §2014:8.4.1.1 requires qualification")]
    [InlineData(2023, "ISO §2023:8.4.2.2.1 requires qualification")]
    public void Permissive_LengthOfADataNameDeclaredTwice_CitesTheEditionsRule(int edition, string rule)
    {
        const string source = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB7726P.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01  G1.
                05  F PIC X.
            01  G2.
                05  F PIC X(3).
            01  K CONSTANT AS LENGTH OF F.
            PROCEDURE DIVISION.
            MAIN-P.
                DISPLAY K.
                STOP RUN.
            """;
        var (ok, errors, warnings) = EditionHarness.CompileFull(source, edition, permissive: true);
        Assert.True(ok, string.Join("\n", errors));
        EditionHarness.AssertHasDiagnostic(warnings, rule);
    }
}
