// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The determination D-LOST-RECORDS (docs/conformance/3/D-LOST-RECORDS.md): where a rule of the standard takes records away and the program is left
/// with no I-O status, no exception condition and no USE procedure to tell it, the run unit says so on standard error and goes on as the rule gives.
/// A suite case shows the standard output only, so the report is asserted here, through a separate process. What the programs do is pinned by the
/// suite cases <c>sort_giving_indexed_in_signed_key_order</c>, <c>sort_using_ends_at_a_too_large_record_number</c> and
/// <c>item8_restores_the_file_status_without_a_use</c>.
/// <para>Each test counts the records by hand from its program. One that shows a report has a control beside it in which the program IS told, and
/// standard error stays empty.</para>
/// </summary>
public sealed class LostRecordsReportTests
{
    private const string Report = "Wise Owl COBOL: ";

    private static (string Out, string Err) Run(string source, int edition = 2023)
    {
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source);
        Assert.True(exit == 0, $"exit {exit}: a report changes no termination status\n{stderr}");
        return (stdout, stderr);
    }

    /// <summary>Four records in the order -100, -5, 5, 7 go to an indexed file with an alphanumeric record key: "-005", "+005" and "+007" are below
    /// "-100", so the WRITEs of three have '21' (§2023:9.1.13.5 GR1) and the as-if CLOSE leaves '00' (§2023:14.9.40.4 GR15).</summary>
    private static string SignedKey(string id, string status, string declaratives, string after) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT IDX ASSIGN TO "{id}.dat" ORGANIZATION IS INDEXED
                ACCESS MODE IS SEQUENTIAL RECORD KEY IS X-KEY {status}.
            SELECT SW ASSIGN TO "{id}w.dat".
        DATA DIVISION.
        FILE SECTION.
        FD  IDX.
        01  X-REC.
            05 X-KEY PIC X(4).
            05 X-TAG PIC X.
        SD  SW.
        01  S-REC.
            05 S-KEY PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER.
            05 S-TAG PIC X.
        WORKING-STORAGE SECTION.
        01  XS PIC XX VALUE "??".
        PROCEDURE DIVISION.
        {declaratives}
        MAIN-S SECTION.
        MAIN-P.
            SORT SW ON ASCENDING KEY S-KEY
                INPUT PROCEDURE IS REL-S GIVING IDX.
            {after}
            STOP RUN.
        REL-S SECTION.
        REL-P.
            MOVE 5 TO S-KEY.
            RELEASE S-REC.
            MOVE -5 TO S-KEY.
            RELEASE S-REC.
            MOVE 7 TO S-KEY.
            RELEASE S-REC.
            MOVE -100 TO S-KEY.
            RELEASE S-REC.
        """;

    [Theory]
    [InlineData(85, "§1985:XI.4.4.4 GR12")]
    [InlineData(2002, "ISO §2002:14.8.36.3 GR14")]
    [InlineData(2023, "ISO §2023:14.9.40.4 GR15")]
    public void A_sort_reports_the_records_its_giving_file_did_not_get(int edition, string rule)
    {
        var (stdout, stderr) = Run(SignedKey($"LRSGV{edition}", "FILE STATUS IS XS", "", "DISPLAY XS."), edition);
        Assert.Equal("00", stdout);
        Assert.Contains("did not write 3 of its records to the GIVING file IDX: an implicit WRITE had I-O status 21", stderr, StringComparison.Ordinal);
        Assert.Contains(rule, stderr, StringComparison.Ordinal);
        Assert.Equal(1, stderr.Split(Report).Length - 1);   // one report to a file, not one to a record
    }

    /// <summary>A file with no FILE STATUS clause has no item to tell the program: the same report.</summary>
    [Fact]
    public void A_sort_reports_them_for_a_file_with_no_file_status_clause() =>
        Assert.Contains("did not write 3 of its records", Run(SignedKey("LRSGN", "", "", "DISPLAY \"END\".")).Err, StringComparison.Ordinal);

    /// <summary>A USE procedure ran for each WRITE, so the program has been told.</summary>
    [Fact]
    public void A_sort_reports_nothing_that_a_use_procedure_was_told()
    {
        var (stdout, stderr) = Run(SignedKey("LRSGU", "FILE STATUS IS XS",
            "DECLARATIVES.\nU-S SECTION.\n    USE AFTER STANDARD EXCEPTION PROCEDURE ON IDX.\nU-P.\n    DISPLAY \"USE \" XS.\nEND DECLARATIVES.", "DISPLAY XS."));
        Assert.Equal("USE 21\nUSE 21\nUSE 21\n00", stdout);
        Assert.Equal("", stderr);
    }

    /// <summary>Two USING files with the keys 1, 2 and 2, 3: the key of the second record 2 is "not greater than" the last one's, '21' (§2023:14.9.51.4 GR42a), which ends the MERGE (§2023:14.9.24.4 GR12b), so
    /// two of the four records are not written.</summary>
    private static string DuplicateMerge(string id, string status) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F1 ASSIGN TO "{id}1.dat".
            SELECT F2 ASSIGN TO "{id}2.dat".
            SELECT IDX ASSIGN TO "{id}x.dat" ORGANIZATION IS INDEXED
                ACCESS MODE IS SEQUENTIAL RECORD KEY IS X-KEY {status}.
            SELECT SW ASSIGN TO "{id}w.dat".
        DATA DIVISION.
        FILE SECTION.
        FD  F1.
        01  F1-REC PIC X.
        FD  F2.
        01  F2-REC PIC X.
        FD  IDX.
        01  X-REC.
            05 X-KEY PIC X.
        SD  SW.
        01  S-REC.
            05 S-KEY PIC X.
        WORKING-STORAGE SECTION.
        01  XS PIC XX VALUE "??".
        PROCEDURE DIVISION.
        MAIN-P.
            OPEN OUTPUT F1 F2.
            MOVE "1" TO F1-REC.
            WRITE F1-REC.
            MOVE "2" TO F1-REC.
            WRITE F1-REC.
            MOVE "2" TO F2-REC.
            WRITE F2-REC.
            MOVE "3" TO F2-REC.
            WRITE F2-REC.
            CLOSE F1 F2.
            MERGE SW ON ASCENDING KEY S-KEY USING F1 F2 GIVING IDX.
            DISPLAY XS.
            STOP RUN.
        """;

    [Fact]
    public void A_terminated_merge_counts_the_records_it_never_attempted_when_no_status_item_tells()
    {
        var (stdout, stderr) = Run(DuplicateMerge("LRMGN", ""));
        Assert.Equal("??", stdout);
        Assert.Contains("did not write 2 of its records to the GIVING file IDX: an implicit WRITE had I-O status 21", stderr, StringComparison.Ordinal);
    }

    /// <summary>The terminated MERGE makes no as-if CLOSE, so the FILE STATUS item holds the '21': the program is told.</summary>
    [Fact]
    public void A_terminated_merge_reports_nothing_its_file_status_item_holds()
    {
        var (stdout, stderr) = Run(DuplicateMerge("LRMGS", "FILE STATUS IS XS"));
        Assert.Equal("21", stdout);
        Assert.Equal("", stderr);
    }

    /// <summary>The records 9 and 10 of a relative file whose RELATIVE KEY item has <paramref name="digits"/> digits: with one, the as-if READ of record 10 has the at end
    /// condition '14' (§2023:9.1.13.4 GR2), which its AT END phrase takes (§2023:14.9.40.4 GR12b).</summary>
    private static string RelativeUsing(string id, int digits) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT RW ASSIGN TO "{id}.dat" ORGANIZATION IS RELATIVE
                ACCESS MODE IS RANDOM RELATIVE KEY IS WK.
            SELECT RL ASSIGN TO "{id}.dat" ORGANIZATION IS RELATIVE
                ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS RK
                FILE STATUS IS RS.
            SELECT O1 ASSIGN TO "{id}o.dat".
            SELECT SW ASSIGN TO "{id}w.dat".
        DATA DIVISION.
        FILE SECTION.
        FD  RW.
        01  W-REC PIC X.
        FD  RL.
        01  R-REC PIC X.
        FD  O1.
        01  O-REC PIC X.
        SD  SW.
        01  S-REC PIC X.
        WORKING-STORAGE SECTION.
        01  RS PIC XX.
        01  WK PIC 99.
        01  RK PIC 9({digits}).
        PROCEDURE DIVISION.
        MAIN-P.
            OPEN OUTPUT RW.
            MOVE "A" TO W-REC.
            MOVE 9 TO WK.
            WRITE W-REC.
            MOVE 10 TO WK.
            WRITE W-REC.
            CLOSE RW.
            SORT SW ON ASCENDING KEY S-REC USING RL GIVING O1.
            DISPLAY RS.
            STOP RUN.
        """;

    [Fact]
    public void A_sort_reports_the_records_of_a_using_file_a_small_relative_key_leaves_unread()
    {
        var (stdout, stderr) = Run(RelativeUsing("LRREL1", 1));
        Assert.Equal("00", stdout);
        Assert.Contains("did not take the last records of the USING file RL: an implicit READ had I-O status 14", stderr, StringComparison.Ordinal);
        Assert.Equal("", Run(RelativeUsing("LRREL2", 2)).Err);   // the control: a key that holds the record number
    }

    /// <summary>§2023:14.6.13.1.3 GR8's ROLLBACK after a READ of a closed file ('47') under APPLY COMMIT: the FILE STATUS item is '00' again (§2023:14.9.36.4 GR3).</summary>
    [Fact]
    public void The_rollback_a_fatal_status_causes_is_reported_with_the_status_it_takes_away()
    {
        static string Program(string id, string read) => $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {id}.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "{id}.dat" FILE STATUS IS FS.
            I-O-CONTROL.
                APPLY COMMIT ON F.
            DATA DIVISION.
            FILE SECTION.
            FD  F.
            01  R PIC X(3).
            WORKING-STORAGE SECTION.
            01  FS PIC XX.
            PROCEDURE DIVISION.
            MAIN-P.
                OPEN OUTPUT F.
                CLOSE F.
                COMMIT.
                {read}
                ROLLBACK.
                DISPLAY FS.
                STOP RUN.
            """;
        var (stdout, stderr) = Run(Program("LRI8A", "READ F."));
        Assert.Equal("00", stdout);
        Assert.Contains("I-O status 47 on file F is a fatal exception condition for a file under APPLY COMMIT, so a ROLLBACK is executed", stderr, StringComparison.Ordinal);
        Assert.Equal("", Run(Program("LRI8B", "CONTINUE.")).Err);   // the control: a ROLLBACK the program wrote is no report
    }

    /// <summary>A RELEASE outside the range of an input procedure (§2023:14.9.32.4 GR1), before the SORT and in its output procedure, releases nothing with checking
    /// not enabled (D-FATAL-UNCHECKED).</summary>
    [Fact]
    public void A_release_that_no_sort_takes_is_reported_once()
    {
        static string Program(string id, string stray) => $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {id}.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT SW ASSIGN TO "{id}w.dat".
            DATA DIVISION.
            FILE SECTION.
            SD  SW.
            01  S-REC PIC X(4).
            PROCEDURE DIVISION.
            MAIN-S SECTION.
            MAIN-P.
                MOVE "LOST" TO S-REC.
                {stray}
                SORT SW ON ASCENDING KEY S-REC
                    INPUT PROCEDURE IS REL-S OUTPUT PROCEDURE IS RET-S.
                STOP RUN.
            REL-S SECTION.
            REL-P.
                MOVE "KEPT" TO S-REC.
                RELEASE S-REC.
            RET-S SECTION.
            RET-P.
                MOVE "LATE" TO S-REC.
                {stray}
                RETURN SW AT END DISPLAY "NONE" NOT AT END DISPLAY S-REC.
                RETURN SW AT END DISPLAY "NONE" NOT AT END DISPLAY S-REC.
            """;
        var (stdout, stderr) = Run(Program("LRREL3", "RELEASE S-REC."));
        Assert.Equal("KEPT\nNONE", stdout);
        Assert.Contains("a RELEASE for the sort file SW released no record", stderr, StringComparison.Ordinal);
        Assert.Contains("ISO §2023:14.9.32.4 GR1", stderr, StringComparison.Ordinal);
        Assert.Equal(1, stderr.Split(Report).Length - 1);
        Assert.Equal("", Run(Program("LRREL4", "CONTINUE.")).Err);
    }

    /// <summary>§1985:VII.3.8.4 GR10: the RELEASE of a record outside the RECORD clause's range is unsuccessful and sets no I-O status.</summary>
    [Fact]
    public void A_release_outside_the_record_range_is_reported_at_85()
    {
        var (stdout, stderr) = Run("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. LRREL5.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT SW ASSIGN TO "lrrel5w.dat".
            DATA DIVISION.
            FILE SECTION.
            SD  SW RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS
                DEPENDING ON SL.
            01  S-REC.
                05 S-KEY PIC X(3).
                05 S-REST PIC X(3).
            WORKING-STORAGE SECTION.
            01  SL PIC 9.
            PROCEDURE DIVISION.
            MAIN-S SECTION.
            MAIN-P.
                SORT SW ON ASCENDING KEY S-KEY
                    INPUT PROCEDURE IS REL-S OUTPUT PROCEDURE IS RET-S.
                STOP RUN.
            REL-S SECTION.
            REL-P.
                MOVE "AAAAAA" TO S-REC.
                MOVE 7 TO SL.
                RELEASE S-REC.
            RET-S SECTION.
            RET-P.
                RETURN SW AT END DISPLAY "NONE".
            """, 85);
        Assert.Equal("NONE", stdout);
        Assert.Contains("a 7-byte record is outside the record range 3 to 6 (§1985:VII.3.8.4 GR10)", stderr, StringComparison.Ordinal);
    }
}
