// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE EC-I-O CONDITION A LINE-FRAMED WRITE OR REWRITE REFUSAL RAISES IS THE ONE ITS EDITION'S I-O STATUS NAMES
/// (kb/Work PB5900; docs/FILES_DESIGN.md D33). A WRITE or REWRITE whose record area holds a character outside the line
/// set of a LINE-SEQUENTIAL file is COBOL-2023's '71', "An attempt was made to rewrite or write a record to a line
/// sequential file" (§2023:9.1.13.10 GR1), whose condition is EC-I-O-RECORD-CONTENT (the '7' class, §2023:9.1.13.1).
/// §2002:9.1.12 and §2014:9.1.12 list no '71'; a condition the implementor adds is a 9x that "shall not duplicate any
/// condition specified by the I-O status values 00 through 61" (§2002:9.1.12.9 item 1), so at those editions the program
/// is told '99', and "The exception condition depends on the first character of the I-O status value" (§2002:9.1.12,
/// §2014:9.1.12): the '9' class, EC-I-O-IMP. A condition named from the runtime's 2023 status instead of the program's
/// status (<c>CobolFile.IoConditionName</c> reads <c>FileConnector.ProgramStatus</c>) would raise EC-I-O-RECORD-CONTENT at
/// 2002 and fail here.
/// <para>Both of a raised condition's consumers are pinned, with EC-I-O checking enabled: a USE procedure, which sees the
/// status and the condition through FUNCTION EXCEPTION-STATUS and resumes; and no USE procedure, where the condition is
/// fatal ('7x' by §2023:9.1.13.1, and this implementation's '99' by <c>IoStatus1985.IsCritical</c>) and ends the run unit
/// naming it. The checking-off output golden is <c>wiseowl/cases/14.8.47@2002-WRITE-STATEMENT/pb5900_io_status_2002_values</c>.</para>
/// </summary>
public sealed class LineSequentialRefusalConditionTests
{
    /// <summary>A program writing, then rewriting, a LINE-SEQUENTIAL record whose area holds the line delimiter (X"0A",
    /// the symbolic character LFC), with EC-I-O checking on; <paramref name="declaratives"/> is the DECLARATIVES part.</summary>
    private static string Program(string pid, string declaratives) =>
        "       >>TURN EC-I-O CHECKING ON\n"
        + "       IDENTIFICATION DIVISION.\n"
        + $"       PROGRAM-ID. {pid}.\n"
        + "       ENVIRONMENT DIVISION.\n"
        + "       CONFIGURATION SECTION.\n"
        + "       SPECIAL-NAMES.\n"
        + "           SYMBOLIC CHARACTERS LFC IS 11.\n"
        + "       INPUT-OUTPUT SECTION.\n"
        + "       FILE-CONTROL.\n"
        + $"           SELECT LSF ASSIGN TO \"{pid}.DAT\"\n"
        + "               ORGANIZATION IS SEQUENTIAL\n"
        + "               RECORD DELIMITER IS LINE-SEQUENTIAL\n"
        + "               FILE STATUS IS FSL.\n"
        + "       DATA DIVISION.\n"
        + "       FILE SECTION.\n"
        + "       FD  LSF\n"
        + "           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS\n"
        + "               DEPENDING ON LL.\n"
        + "       01  LREC        PIC X(8).\n"
        + "       WORKING-STORAGE SECTION.\n"
        + "       01  FSL         PIC XX.\n"
        + "       01  LL          PIC 99.\n"
        + "       PROCEDURE DIVISION.\n"
        + declaratives
        + "       MAIN SECTION.\n"
        + "       MAIN-PARA.\n"
        + "           OPEN OUTPUT LSF.\n"
        + "           DISPLAY \"OPEN \" FSL.\n"
        + "           MOVE 3 TO LL.\n"
        + "           MOVE \"A\" TO LREC (1:1).\n"
        + "           MOVE LFC TO LREC (2:1).\n"
        + "           MOVE \"B\" TO LREC (3:1).\n"
        + "           WRITE LREC.\n"
        + "           DISPLAY \"W1 \" FSL.\n"
        + "           MOVE 4 TO LL.\n"
        + "           MOVE \"GOOD\" TO LREC.\n"
        + "           WRITE LREC.\n"
        + "           DISPLAY \"W2 \" FSL.\n"
        + "           CLOSE LSF.\n"
        + "           OPEN I-O LSF.\n"
        + "           READ LSF.\n"
        + "           DISPLAY \"R1 \" FSL \" \" LREC (1:4).\n"
        + "           MOVE \"G\" TO LREC (1:1).\n"
        + "           MOVE LFC TO LREC (2:1).\n"
        + "           REWRITE LREC.\n"
        + "           DISPLAY \"RW1 \" FSL.\n"
        + "           CLOSE LSF.\n"
        + "           STOP RUN.\n";

    /// <summary>A format 3 USE naming EC-I-O for the file, which shows the status and FUNCTION EXCEPTION-STATUS (trimmed by
    /// the reference modification to the condition's length) and resumes at the next statement.</summary>
    private static string ResumingUse(int nameLength) =>
        "       DECLARATIVES.\n"
        + "       LSF-EXC SECTION.\n"
        + "           USE AFTER EXCEPTION CONDITION EC-I-O FILE LSF.\n"
        + "       LSF-EXC-PARA.\n"
        + $"           DISPLAY \"USE \" FSL \" \" FUNCTION EXCEPTION-STATUS (1:{nameLength})\n"
        + "           RESUME AT NEXT STATEMENT.\n"
        + "       END DECLARATIVES.\n";

    [Theory]
    [InlineData(2002, "99", "EC-I-O-IMP")]
    [InlineData(2014, "99", "EC-I-O-IMP")]
    [InlineData(2023, "71", "EC-I-O-RECORD-CONTENT")]
    public void TheRefusal_WithAUseProcedure_RaisesTheEditionsCondition(int edition, string status, string condition)
    {
        var (ok, stdout, detail) = EditionHarness.CompileAndRun(
            Program($"P59U{edition % 100:00}", ResumingUse(condition.Length)), edition);
        Assert.True(ok, $"--std {edition}: {detail}\n{stdout}");
        Assert.Equal(
            $"OPEN 00\nUSE {status} {condition}\nW1 {status}\nW2 00\nR1 00 GOOD\nUSE {status} {condition}\nRW1 {status}",
            stdout.Replace("\r\n", "\n").Trim());
    }

    [Theory]
    [InlineData(2002, "99", "EC-I-O-IMP")]
    [InlineData(2014, "99", "EC-I-O-IMP")]
    [InlineData(2023, "71", "EC-I-O-RECORD-CONTENT")]
    public void TheRefusal_WithNoUseProcedure_IsFatal_NamingTheEditionsCondition(int edition, string status, string condition)
    {
        var (ok, stdout, detail) = EditionHarness.CompileAndRun(Program($"P59N{edition % 100:00}", ""), edition);
        Assert.False(ok, $"--std {edition}: expected abnormal termination on {condition}; ran clean with stdout:\n{stdout}");
        Assert.Equal("OPEN 00", stdout.Replace("\r\n", "\n").Trim());
        Assert.Contains($"abnormal run-unit termination: {condition} (fatal): I-O status {status}", detail);
    }
}
