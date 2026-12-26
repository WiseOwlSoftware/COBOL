// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ A REFUSED CLAUSE OR ENTRY OF A FILE OR REPORT DESCRIPTION DRAWS NO FALSE SECOND REPORT (kb/Work PB9356). A rule that asks what
/// the program WROTE (is the report named in a REPORT clause, does the file have a LINAGE clause, is the record in a file
/// description entry, is the file described in an SD) answers from what the binder BOUND, and a refused clause or entry is not
/// bound, so the program would be told that it lacks what it has. Each program has exactly one fault, and the whole list of its
/// diagnostics is pinned, code and line. The complement (<see cref="AWellFormedOrTrulyFaultyProgram_IsStillJudged"/>) holds the same
/// rules to their own faults.</summary>
public sealed class RefusedDescriptionFollowOnTests
{
    private const string SelectPrt = "SELECT PRT ASSIGN TO \"P.TXT\"";
    private const string Report = "REPORT SECTION.\nRD R1.\n01 DE-1 TYPE DE LINE PLUS 1.\n   02 COLUMN 1 PIC X VALUE \"A\".";
    private const string Print = "OPEN OUTPUT PRT.\nINITIATE R1.\nGENERATE DE-1.\nTERMINATE R1.\nCLOSE PRT.";
    private const string SelectSrt = "SELECT SRT ASSIGN TO \"S.TXT\"";
    private const string SortRecord = "01 S-R.\n   02 S-K PIC X.";
    private const string Sort = "SORT SRT ON ASCENDING KEY S-K INPUT PROCEDURE P-2\n    OUTPUT PROCEDURE P-3.\nSTOP RUN.\n"
        + "P-2.\nMOVE \"A\" TO S-K OF SRT.\nRELEASE S-R.\nP-3.\nRETURN SRT AT END CONTINUE END-RETURN.";

    /// <summary>The kinds of refusal, each a FILE-CONTROL entry, the file section, the report section and the procedure division, with
    /// the one diagnostic each owes and the text it is reported at.</summary>
    public static TheoryData<string, string, string, string, string, string, string> RefusedPrograms => new()
    {
        // §1985:XIII.3.5.3 SR1, §2023:13.14.3 SR1: R1 is named in a REPORT clause. §1985:XIII.3.2.3 SR4, §2023:13.4.5.3 SR8: its file has no records.
        { "REPORT clause, relative file", SelectPrt + "\nORGANIZATION IS RELATIVE.", "FD PRT\nREPORT IS R1.", Report, Print, "COBOL2604", "REPORT IS R1" },
        { "REPORT clause, relative file, ACCESS RANDOM", SelectPrt + "\nORGANIZATION IS RELATIVE\nACCESS MODE IS RANDOM RELATIVE KEY IS W.", "FD PRT\nREPORT IS R1.", Report, Print, "COBOL2604", "REPORT IS R1" },
        { "REPORT clause, external relative file with a RECORD clause", SelectPrt + "\nORGANIZATION IS RELATIVE.", "FD PRT IS EXTERNAL\nRECORD CONTAINS 40 CHARACTERS\nREPORT IS R1.", Report, Print, "COBOL2604", "REPORT IS R1" },
        { "REPORT clause, indexed file", SelectPrt + "\nORGANIZATION IS INDEXED\nRECORD KEY IS WX.", "FD PRT\nREPORT IS R1.", Report, Print, "COBOL2604", "REPORT IS R1" },
        { "REPORT clause, indexed file with records", SelectPrt + "\nORGANIZATION IS INDEXED\nRECORD KEY IS PK.", "FD PRT\nREPORT IS R1.\n01 P-R.\n   02 PK PIC X(4).", Report, Print, "COBOL2604", "REPORT IS R1" },
        // The LINAGE clause is written: LINAGE-COUNTER is not told that no entry has one.
        { "LINAGE clause, relative file", SelectPrt + "\nORGANIZATION IS RELATIVE.", "FD PRT\nLINAGE IS 20 LINES.\n01 P-R PIC X(4).", "", "OPEN OUTPUT PRT.\nMOVE LINAGE-COUNTER TO W.\nMOVE LINAGE-COUNTER OF PRT TO W.\nWRITE P-R AFTER ADVANCING 1 LINE.", "COBOL2604", "LINAGE IS 20" },
        { "LINAGE clause, report file", SelectPrt + ".", "FD PRT REPORT IS R1\nLINAGE IS 20 LINES.", Report, Print + "\nMOVE LINAGE-COUNTER TO W.", "COBOL2604", "LINAGE IS 20" },
        // Of two descriptions of one file the first stands, but nothing is judged as if the second had not been written.
        { "second FD with the REPORT clause", SelectPrt + ".", "FD PRT.\n01 P-R PIC X.\nFD PRT REPORT IS R1.", Report, Print, "COBOL4250", "FD PRT REPORT" },
        { "second FD, its record and its LINAGE clause", SelectPrt + ".", "FD PRT.\n01 P-R PIC X.\nFD PRT LINAGE IS 9 LINES.\n01 P-R2 PIC X.", "", "OPEN OUTPUT PRT.\nWRITE P-R2.\nWRITE P-R AT END-OF-PAGE CONTINUE END-WRITE.\nMOVE LINAGE-COUNTER TO W.\nMOVE \"A\" TO P-R2 OF PRT.\nCLOSE PRT.", "COBOL4250", "FD PRT LINAGE" },
        { "second FD with the record key", SelectPrt + "\nORGANIZATION IS INDEXED RECORD KEY IS PK2.", "FD PRT.\n01 P-R.\n   02 PK PIC X.\nFD PRT\nIS GLOBAL.\n01 P-R2.\n   02 PK2 PIC X.", "", "CONTINUE.", "COBOL4250", "FD PRT\nIS GLOBAL" },
        { "SD after an FD", SelectSrt + ".", "FD SRT.\n01 S-RF PIC X.\nSD SRT.\n" + SortRecord, "", Sort, "COBOL4250", "SD SRT" },
        { "SD after an FD, MERGE", SelectSrt + ".", "FD SRT.\n01 S-RF PIC X.\nSD SRT.\n" + SortRecord, "", "MERGE SRT ON ASCENDING KEY S-K USING SRT SRT\n    GIVING SRT.", "COBOL4250", "SD SRT" },
        { "FD after an SD", SelectSrt + ".", "SD SRT.\n" + SortRecord + "\nFD SRT.\n01 S-RF PIC X.", "", "OPEN INPUT SRT.\nREAD SRT AT END CONTINUE END-READ.\nWRITE S-RF.\nCLOSE SRT.", "COBOL4250", "FD SRT" },
        { "second RD with the CONTROL clause", SelectPrt + ".", "FD PRT REPORT IS R1.", Report + "\nRD R1 CONTROL IS W.\n01 DE-2 TYPE DE LINE PLUS 1.\n   02 COLUMN 1 PIC X VALUE \"A\".", "OPEN OUTPUT PRT.\nINITIATE R1.\nGENERATE R1.\nTERMINATE R1.", "COBOL4250", "RD R1 CONTROL" },
        // §1985:XIII.3.8.3 SR4 to SR7, §2023:13.18.39.3 SR6: no line is judged by a page region one of whose integers is refused.
        { "PAGE clause, limit 0", SelectPrt + ".", "FD PRT REPORT IS R1.", Report.Replace("RD R1.", "RD R1 PAGE LIMIT 0 LINES.").Replace("LINE PLUS 1", "LINE PLUS 2") + "\n01 TYPE PH LINE 1.\n   02 COLUMN 1 PIC X VALUE \"H\".", Print, "COBOL2386", "PAGE LIMIT 0" },
        { "PAGE clause, HEADING past the limit, relative line", SelectPrt + ".", "FD PRT REPORT IS R1.", Report.Replace("RD R1.", "RD R1 PAGE LIMIT 10 LINES\nHEADING 12."), Print, "COBOL2744", "HEADING 12" },
        { "PAGE clause, HEADING past the limit, absolute line", SelectPrt + ".", "FD PRT REPORT IS R1.", Report.Replace("RD R1.", "RD R1 PAGE LIMIT 10 LINES\nHEADING 12.").Replace("LINE PLUS 1", "LINE 5"), Print, "COBOL2744", "HEADING 12" },
        { "PAGE clause, FIRST DETAIL past LAST DETAIL", SelectPrt + ".", "FD PRT REPORT IS R1.", Report.Replace("RD R1.", "RD R1 PAGE LIMIT 10 LINES\nFIRST DETAIL 5 LAST DETAIL 3.").Replace("LINE PLUS 1", "LINE 4"), Print, "COBOL2744", "FIRST DETAIL 5" },
        { "PAGE clause, FIRST DETAIL past LAST DETAIL, NEXT GROUP", SelectPrt + ".", "FD PRT REPORT IS R1.", Report.Replace("RD R1.", "RD R1 PAGE LIMIT 10 LINES\nFIRST DETAIL 5 LAST DETAIL 3.").Replace("DE-1 TYPE DE LINE PLUS 1", "DE-1 TYPE DE LINE PLUS 1 NEXT GROUP 4"), Print, "COBOL2744", "FIRST DETAIL 5" },
    };

    [Theory]
    [MemberData(nameof(RefusedPrograms))]
    public void ARefusedClauseOrEntry_IsTheOneReportOfTheProgram(
        string kind, string select, string files, string reports, string statements, string code, string at)
    {
        foreach (int year in new[] { 85, 2002, 2014, 2023 })
        {
            string source = Program(select, files, reports, statements);
            Assert.Equal([$"{code}@{LineOf(source, at)}"], Diagnose(source, year, kind));
        }
    }

    /// <summary>An ACCESS MODE clause in the entry of a sort file breaks one rule: the entry has no such clause (§1985:XI.2.3.3 SR2,
    /// §2023:12.4.5.2 SR13). The file is not the sequential file whose clause may not say RANDOM (§2023:12.4.5.5.2 SR2).</summary>
    [Theory]
    [InlineData(85, "ACCESS MODE")]
    [InlineData(2002, "SELECT SRT")]
    [InlineData(2014, "SELECT SRT")]
    [InlineData(2023, "SELECT SRT")]
    public void AnAccessModeClauseOfASortFile_IsRefusedAsAClauseASortFileDoesNotHave(int year, string at)
    {
        string source = Program(SelectSrt + "\nACCESS MODE IS RANDOM.", "SD SRT.\n" + SortRecord, "", Sort);
        Assert.Equal([$"COBOL1900@{LineOf(source, at)}"], Diagnose(source, year, "ACCESS MODE, sort file"));
    }

    /// <summary>A refused page width measures no column: "The rightmost column positions of all absolute items shall not exceed the page
    /// width" (§2023:13.18.14.3 SR8 b) is not asked of a width that is refused as zero. Integer-2 begins in 2002 (§2002:13.16.37.1).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ARefusedPageWidth_MeasuresNoColumn(int year)
    {
        string source = Program(SelectPrt + ".", "FD PRT REPORT IS R1.",
            Report.Replace("RD R1.", "RD R1 PAGE LIMIT 10 LINES 0 COLUMNS.").Replace("COLUMN 1", "COLUMN 5"), Print);
        Assert.Equal([$"COBOL2386@{LineOf(source, "0 COLUMNS")}"], Diagnose(source, year, "PAGE clause, width 0"));
    }

    /// <summary>The same rules over programs that have the fault, or none.</summary>
    [Theory]
    [InlineData(SelectPrt + ".", "FD PRT REPORT IS R1.", Report, Print, "")]
    [InlineData(SelectPrt + ".", "FD PRT.\n01 P-R PIC X.", Report, "CONTINUE.", "COBOL2714")]
    [InlineData(SelectPrt + "\nORGANIZATION IS RELATIVE.", "FD PRT.", "", "CONTINUE.", "COBOL1837")]
    [InlineData(SelectPrt + ".", "FD PRT.\n01 P-R PIC X.", "", "MOVE LINAGE-COUNTER TO W.", "COBOL5997")]
    [InlineData(SelectPrt + "\nACCESS MODE IS RANDOM.", "FD PRT.\n01 P-R PIC X.", "", "CONTINUE.", "COBOL1858")]
    [InlineData(SelectSrt + ".", "FD SRT.\n" + SortRecord, "", "SORT SRT ON ASCENDING KEY S-K USING SRT GIVING SRT.", "COBOL1757")]
    [InlineData(SelectPrt + ".", "FD PRT REPORT IS R1.", "REPORT SECTION.\nRD R1 PAGE LIMIT 10 LINES HEADING 6 FIRST DETAIL 6.\n01 DE-1 TYPE DE LINE 5.\n   02 COLUMN 1 PIC X VALUE \"A\".", Print, "COBOL2199")]
    public void AWellFormedOrTrulyFaultyProgram_IsStillJudged(string select, string files, string reports, string statements, string code)
    {
        var found = Diagnose(Program(select, files, reports, statements), 85, code).Select(d => d.Split('@')[0]);
        Assert.Equal(code.Length == 0 ? [] : [code], found);
    }

    private static string Program(string select, string files, string reports, string statements) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PRB.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
        {select}
        DATA DIVISION.
        FILE SECTION.
        {files}
        WORKING-STORAGE SECTION.
        01 W  PIC 9(4) VALUE 1.
        01 WX PIC X(4).
        {reports}
        PROCEDURE DIVISION.
        P-1.
        {statements}
        P-9.
        STOP RUN.

        """.ReplaceLineEndings("\n");

    private static int LineOf(string source, string text)
    {
        int at = source.IndexOf(text, StringComparison.Ordinal);
        Assert.True(at >= 0, $"the program does not write '{text}'");
        return source[..at].Count(c => c == '\n') + 1;
    }

    /// <summary>Every diagnostic of the program, errors and warnings, as <c>code@line</c> in the order reported.</summary>
    private static List<string> Diagnose(string source, int year, string kind)
    {
        string path = Path.Combine(Path.GetTempPath(), $"followon_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(year) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, $"{kind} at {year}: {string.Join("\n", diags.Diagnostics)}");
            var edition = new EditionContext(EditionInfo.Of(year));
            new CompilationGroupBinder().Bind(tree!, edition);
            return [.. edition.Diagnostics.Concat(edition.Warnings).Select(d => Regex.Match(d, @"\((\d+),\d+\).*?(COBOL\d{4})", RegexOptions.Singleline) is { Success: true } m
                ? $"{m.Groups[2].Value}@{m.Groups[1].Value}" : d)];
        }
        finally { FileHarness.TryDelete(path); }
    }
}
