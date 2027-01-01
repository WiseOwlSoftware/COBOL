// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>One refused entry or clause gives one message. One program that every edition accepts names each of its files, records,
/// tables and items in several statements; each case changes one place of it and states the one message, as <c>code@line</c>, that the change
/// deserves. A message at another line judges an entry or a statement that is right.</summary>
public sealed class RefusedEntryTests
{
    private const string Right = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. SWEEPP.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT SEQ-F ASSIGN TO "seq.dat"
                ORGANIZATION IS SEQUENTIAL
                FILE STATUS IS WS-STATUS.
            SELECT REL-F ASSIGN TO "rel.dat"
                ORGANIZATION IS RELATIVE
                ACCESS MODE IS DYNAMIC
                RELATIVE KEY IS WS-RK
                FILE STATUS IS WS-STATUS.
            SELECT IDX-F ASSIGN TO "idx.dat"
                ORGANIZATION IS INDEXED
                ACCESS MODE IS DYNAMIC
                RECORD KEY IS IDX-KEY
                FILE STATUS IS WS-STATUS.
            SELECT SRT-F ASSIGN TO "srt.dat".
            SELECT PRT-F ASSIGN TO "prt.dat".
        DATA DIVISION.
        FILE SECTION.
        FD  SEQ-F
            BLOCK CONTAINS 10 RECORDS
            RECORD CONTAINS 30 CHARACTERS.
        01  SEQ-REC.
            05  SEQ-ID         PIC 9(5).
            05  SEQ-NAME       PIC X(20).
            05  SEQ-AMT        PIC 9(5).
        FD  REL-F.
        01  REL-REC.
            05  REL-ID         PIC 9(5).
            05  REL-TXT        PIC X(20).
        FD  IDX-F.
        01  IDX-REC.
            05  IDX-KEY        PIC X(5).
            05  IDX-TXT        PIC X(20).
        SD  SRT-F.
        01  SRT-REC.
            05  SRT-KEY        PIC 9(5).
            05  SRT-TXT        PIC X(25).
        FD  PRT-F
            LINAGE IS 60 LINES WITH FOOTING AT 55.
        01  PRT-REC            PIC X(80).
        WORKING-STORAGE SECTION.
        77  WS-RK              PIC 9(5).
        01  WS-STATUS          PIC XX.
        01  WS-N               PIC 9(3) VALUE 1.
        01  WS-TABLE.
            05  WS-CNT         PIC 9(3) VALUE 5.
            05  WS-ROW OCCURS 1 TO 10 TIMES DEPENDING ON WS-CNT
                       ASCENDING KEY IS WS-KEY INDEXED BY RX.
                10  WS-KEY     PIC 9(5).
                10  WS-COLS.
                    15  WS-CELL OCCURS 4 TIMES INDEXED BY CX PIC S9(5)V99.
                    15  WS-NOTE PIC X(8).
        01  WS-DATE            PIC 9(8).
        01  WS-DATE-R REDEFINES WS-DATE.
            05  WS-YY          PIC 9(4).
            05  WS-MM          PIC 9(2).
            05  WS-DD          PIC 9(2).
        01  WS-AREA.
            05  WS-A1          PIC X(4).
                88  A1-YES     VALUE "YES ".
            05  WS-A2          PIC 9(4) COMP.
            05  WS-A3          PIC S9(4) SIGN IS LEADING SEPARATE.
            05  WS-A4          PIC X(10) JUSTIFIED RIGHT.
            05  WS-A5          PIC ZZ,ZZ9.99 BLANK WHEN ZERO.
        66  WS-A12 RENAMES WS-A1 THRU WS-A2.
        01  WS-IX              USAGE INDEX.
        01  WS-PT              PIC X(8).
        LINKAGE SECTION.
        01  LK-REC.
            05  LK-A           PIC X(4).
            05  LK-B           PIC 9(4).
        PROCEDURE DIVISION USING LK-REC.
        MAIN-PARA.
            OPEN INPUT SEQ-F OUTPUT PRT-F I-O REL-F IDX-F
            READ SEQ-F AT END MOVE 9 TO SEQ-ID END-READ
            ADD SEQ-ID SEQ-AMT TO WS-N
            MOVE SEQ-NAME TO WS-A4
            MOVE 3 TO WS-RK
            START REL-F KEY IS = WS-RK INVALID KEY CONTINUE END-START
            READ REL-F INVALID KEY DISPLAY REL-TXT END-READ
            MOVE "7" TO IDX-KEY
            READ IDX-F KEY IS IDX-KEY INVALID KEY DISPLAY IDX-TXT END-READ
            REWRITE IDX-REC INVALID KEY CONTINUE END-REWRITE
            WRITE PRT-REC FROM WS-AREA AFTER ADVANCING 2 LINES
                AT EOP DISPLAY LINAGE-COUNTER
            END-WRITE
            SORT SRT-F ON ASCENDING KEY SRT-KEY
                USING SEQ-F GIVING SEQ-F
            PERFORM VARYING RX FROM 1 BY 1 UNTIL RX > WS-CNT
                SET WS-N TO RX
                MOVE WS-N TO WS-KEY (RX)
                PERFORM VARYING CX FROM 1 BY 1 UNTIL CX > 4
                    MOVE 1.5 TO WS-CELL (RX, CX)
                    ADD WS-CELL (RX, CX) TO WS-N
                END-PERFORM
                MOVE "N" TO WS-NOTE (RX)
                MOVE WS-NOTE (RX) (1:2) TO WS-A1
            END-PERFORM
            SET WS-IX TO RX
            SEARCH ALL WS-ROW AT END DISPLAY "NONE"
                WHEN WS-KEY (RX) = 3 DISPLAY WS-NOTE (RX)
            END-SEARCH
            MOVE 20260101 TO WS-DATE
            COMPUTE WS-N = WS-YY / 4 + WS-MM * WS-DD
            IF A1-YES MOVE SPACES TO WS-A12 END-IF
            SET A1-YES TO TRUE
            ADD WS-A2 WS-A3 GIVING WS-A5
            INSPECT WS-A1 TALLYING WS-N FOR ALL "Y"
            STRING WS-A1 DELIMITED BY SIZE INTO WS-DATE-R POINTER WS-N
            UNSTRING WS-A4 DELIMITED BY "," INTO WS-A1 WS-YY
            MOVE SPACES TO WS-PT
            MOVE SPACES TO WS-NOTE (1)
            MOVE LK-A TO WS-A1
            ADD LK-B TO WS-A3
            DISPLAY WS-A3 WS-A5 WS-DATE-R
            CALL "SUB" USING WS-AREA WS-DATE
            CLOSE SEQ-F REL-F IDX-F PRT-F
            STOP RUN.
        """;

    private static void OneMessage(string written, string instead, string expected, string? at1985)
    {
        string right = Right.ReplaceLineEndings("\n");
        int at = right.IndexOf(written, StringComparison.Ordinal);
        Assert.True(at >= 0, $"the program does not hold: {written}");
        string source = string.Concat(right.AsSpan(0, at), instead, right.AsSpan(at + written.Length));
        foreach (int edition in (int[])[85, 2002, 2014, 2023])
            Assert.Equal($"{edition}: {(edition == 85 ? at1985 ?? expected : expected)}", $"{edition}: {string.Join(" ", Errors(source, edition))}");
    }

    private static IEnumerable<string> Errors(string source, int edition) =>
        EditionHarness.Compile(source, EditionHarness.Strict(edition), format: InitialReferenceFormat.Free).Diagnostics
            .Select(message => Regex.Match(message.ToString(), @"\((\d+),\d+\): error (COBOL\d+)")).Where(m => m.Success)
            .Select(m => $"{m.Groups[2].Value}@{m.Groups[1].Value}");

    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheProgram_IsRight(int edition) => Assert.Empty(Errors(Right.ReplaceLineEndings("\n"), edition));

    /// <summary>A level-number (§2023:13.18.33.3) that the entry cannot have. The entry keeps its name, its clauses and its subordinates, so the statements that
    /// name them say nothing.</summary>
    [Theory]
    [InlineData("05  WS-ROW OCCURS", "55  WS-ROW OCCURS", "COBOL1746@51")]
    [InlineData("05  WS-ROW OCCURS", "00  WS-ROW OCCURS", "COBOL1746@51")]
    [InlineData("05  WS-ROW OCCURS", "66  WS-ROW OCCURS", "COBOL1747@51")]
    [InlineData("05  WS-ROW OCCURS", "88  WS-ROW OCCURS", "COBOL1747@51")]
    [InlineData("05  WS-ROW OCCURS", "77  WS-ROW OCCURS", "COBOL2771@51")]
    [InlineData("10  WS-COLS.", "60  WS-COLS.", "COBOL1746@54")]
    [InlineData("10  WS-KEY     PIC", "50  WS-KEY     PIC", "COBOL1746@53")]
    [InlineData("15  WS-CELL", "78  WS-CELL", "COBOL1746@55")]
    [InlineData("01  WS-TABLE.", "50  WS-TABLE.", "COBOL1746@49")]
    [InlineData("01  WS-TABLE.", "02  WS-TABLE.", "COBOL2191@48")]
    [InlineData("01  WS-DATE-R REDEFINES", "02  WS-DATE-R REDEFINES", "COBOL2191@57")]
    [InlineData("01  WS-DATE-R REDEFINES", "61  WS-DATE-R REDEFINES", "COBOL1746@58")]
    [InlineData("01  WS-DATE            PIC", "51  WS-DATE            PIC", "COBOL1746@57")]
    [InlineData("01  SEQ-REC.", "05  SEQ-REC.", "COBOL2771@26")]
    [InlineData("01  SEQ-REC.", "77  SEQ-REC.", "COBOL1746@26")]
    [InlineData("01  SEQ-REC.", "51  SEQ-REC.", "COBOL1746@26")]
    [InlineData("05  SEQ-ID", "55  SEQ-ID", "COBOL1746@27")]
    [InlineData("05  SEQ-NAME ", "03  SEQ-NAME ", "COBOL2771@28")]
    [InlineData("05  WS-A2 ", "04  WS-A2 ", "COBOL2771@65")]
    [InlineData("01  PRT-REC ", "77  PRT-REC ", "COBOL1746@44")]
    [InlineData("66  WS-A12", "65  WS-A12", "COBOL1746@69")]
    [InlineData("88  A1-YES", "89  A1-YES", "COBOL1746@64")]
    [InlineData("01  LK-REC.", "05  LK-REC.", "COBOL2771@73")]
    [InlineData("01  LK-REC.", "77  LK-REC.", "COBOL2771@73")]
    public void ARefusedLevelNumber_KeepsItsEntryInTheRecord(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>The OCCURS clause (§2023:13.18.38.3): the entry stays a table, and what its size, its keys or its indexes would decide is not asked.</summary>
    [Theory]
    [InlineData("WS-CELL OCCURS 4 TIMES", "WS-CELL OCCURS 0 TIMES", "COBOL2386@55")]
    [InlineData("WS-CELL OCCURS 4 TIMES", "WS-CELL OCCURS -4 TIMES", "COBOL7737@55")]
    [InlineData("WS-CELL OCCURS 4 TIMES", "WS-CELL OCCURS NOPE TIMES", "COBOL1547@55")]
    [InlineData("OCCURS 1 TO 10 TIMES", "OCCURS 10 TO 1 TIMES", "COBOL0850@51")]
    [InlineData("DEPENDING ON WS-CNT", "DEPENDING ON WS-CMT", "COBOL0851@51")]
    [InlineData("DEPENDING ON WS-CNT", "DEPENDING ON WS-A4", "COBOL0852@51")]
    [InlineData("OCCURS 1 TO 10 TIMES DEPENDING ON WS-CNT", "OCCURS 1 TO 10 TIMES", "COBOL2789@51")]
    [InlineData("ASCENDING KEY IS WS-KEY", "ASCENDING KEY IS WS-KEZ", "COBOL2353@51")]
    [InlineData("ASCENDING KEY IS WS-KEY", "ASCENDING KEY IS WS-CNT", "COBOL2353@51")]
    [InlineData("01  WS-DATE            PIC 9(8).", "01  WS-DATE            PIC 9(8) OCCURS 3.", "COBOL2404@57")]
    [InlineData("01  WS-AREA.", "01  WS-AREA OCCURS 3.", "COBOL2404@62")]
    [InlineData("WS-CELL OCCURS 4 TIMES", "WS-CELL OCCURS 99999999999999999999 TIMES", "COBOL2427@55")]
    [InlineData("77  WS-RK              PIC 9(5).", "77  WS-RK              PIC 9(5) OCCURS 2.", "COBOL2404@46")]
    [InlineData("15  WS-NOTE PIC X(8)", "15  WS-NOTE REDEFINES WS-CELL PIC X(8)", "COBOL1701@56")]
    public void ARefusedOccursClause_LeavesATableOfAnUndecidedSize(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>The USAGE clause (§2023:13.18.60.3) and the clauses that go with a usage.</summary>
    [Theory]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9(4) INDEX", "COBOL0881@65")]
    [InlineData("WS-A1          PIC X(4)", "WS-A1          PIC X(4) COMP", "COBOL0881@63")]
    [InlineData("WS-A5          PIC ZZ,ZZ9.99", "WS-A5          PIC ZZ,ZZ9.99 PACKED-DECIMAL", "COBOL0881@68")]
    [InlineData("WS-A1          PIC X(4)", "WS-A1          PIC X(4) NATIONAL", "COBOL0881@63", "COBOL0900@63")]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9(4) BIT", "COBOL0881@65", "COBOL0900@65")]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9(4) COMPP", "COBOL1941@65")]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9(4) COMP DISPLAY", "COBOL2423@65")]
    [InlineData("01  WS-IX              USAGE INDEX.", "01  WS-IX              USAGE INDEX VALUE 1.", "COBOL2168@70")]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9(4) FLOAT-SHORT", "COBOL1521@65", "COBOL0900@65")]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9(4) BINARY-LONG", "COBOL0870@65", "COBOL0900@65")]
    [InlineData("WS-A3          PIC S9(4) SIGN", "WS-A3          PIC 9(4) SIGN", "COBOL2422@66")]
    [InlineData("WS-A3          PIC S9(4) SIGN", "WS-A3          PIC X(4) SIGN", "COBOL2422@66")]
    [InlineData("WS-A4          PIC X(10) JUST", "WS-A4          PIC 9(10) JUST", "COBOL2405@67")]
    [InlineData("01  WS-AREA.", "01  WS-AREA JUSTIFIED.", "COBOL2403@62")]
    [InlineData("01  WS-AREA.", "01  WS-AREA BLANK WHEN ZERO.", "COBOL2403@62")]
    public void ARefusedUsage_IsReportedOnce(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>The PICTURE clause (§2023:13.18.40.3): the item has neither a category nor a size, at any place that names it.</summary>
    [Theory]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9V9V9 COMP", "COBOL1934@65")]
    [InlineData("WS-KEY     PIC 9(5)", "WS-KEY     PIC 9(5", "COBOL2147@53")]
    [InlineData("PIC S9(5)V99.\n", "PIC 9S(5)V99.\n", "COBOL1934@55", "COBOL7078@55")]
    [InlineData("SEQ-ID         PIC 9(5)", "SEQ-ID         PIC Q(5)", "COBOL0808@27")]
    [InlineData("WS-NOTE PIC X(8)", "WS-NOTE PIC X(0)", "COBOL2147@56")]
    [InlineData("WS-NOTE PIC X(8)", "WS-NOTE", "COBOL0881@56")]
    [InlineData("INDEXED BY CX PIC S9(5)V99.", "INDEXED BY CX.", "COBOL0881@55")]
    [InlineData("10  WS-COLS.", "10  WS-COLS PIC X(20).", "COBOL2191@54")]
    [InlineData("01  WS-AREA.", "01  WS-AREA PIC X(20).", "COBOL2191@62")]
    [InlineData("WS-A2          PIC 9(4) COMP", "WS-A2          PIC 9(40) COMP", "COBOL0801@65")]
    [InlineData("WS-A1          PIC X(4)", "WS-A1          PIC X(4) PIC X(4)", "COBOL2423@63")]
    [InlineData("77  WS-RK              PIC 9(5).", "77  WS-RK              PIC 9..5.", "COBOL0808@46")]
    [InlineData("WS-CNT         PIC 9(3) VALUE 5", "WS-CNT         PIC 9V(3)V VALUE 5", "COBOL1934@50", "COBOL7078@50")]
    [InlineData("WS-STATUS          PIC XX", "WS-STATUS          PIC XQ", "COBOL0808@47")]
    [InlineData("IDX-KEY        PIC X(5)", "IDX-KEY        PIC V9V(5)", "COBOL1934@36", "COBOL7078@36")]
    [InlineData("SRT-KEY        PIC 9(5)", "SRT-KEY        PIC V9V(5)", "COBOL1934@40", "COBOL7078@40")]
    [InlineData("WS-A1          PIC X(4)", "WS-A1          PIC X(4)S", "COBOL1934@63")]
    [InlineData("WS-DATE            PIC 9(8)", "WS-DATE            PIC 9(8)Q", "COBOL0808@57")]
    [InlineData("WS-CNT         PIC 9(3) VALUE 5", "WS-CNT         PIC 9(3) VALUE \"A\"", "COBOL1657@50")]
    [InlineData("WS-CNT         PIC 9(3) VALUE 5", "WS-CNT         PIC 9(3) VALUE FIVE", "COBOL1639@50")]
    [InlineData("VALUE \"YES \".", "VALUE 5.", "COBOL1657@64")]
    [InlineData("88  A1-YES     VALUE \"YES \".", "88  A1-YES.", "COBOL1747@64")]
    public void ARefusedPicture_GivesNoCategoryAndNoSize(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>REDEFINES (§2023:13.18.44.3) and RENAMES (§2023:13.18.45.3).</summary>
    [Theory]
    [InlineData("WS-DATE-R REDEFINES WS-DATE", "WS-DATE-R REDEFINES WS-DATF", "COBOL1654@58")]
    [InlineData("WS-DATE-R REDEFINES WS-DATE", "WS-DATE-R REDEFINES WS-STATUS", "COBOL2739@58")]
    [InlineData("05  WS-MM          PIC 9(2).", "05  WS-MM REDEFINES WS-DATE PIC 9(2).", "COBOL1654@60")]
    [InlineData("WS-DATE-R REDEFINES WS-DATE", "WS-DATE-R REDEFINES WS-DATE-R", "COBOL1654@58")]
    [InlineData("01  IDX-REC.", "01  IDX-REC REDEFINES REL-REC.", "COBOL2739@35")]
    [InlineData("RENAMES WS-A1 THRU WS-A2", "RENAMES WS-A1 THRU WS-A9", "COBOL1655@69")]
    [InlineData("RENAMES WS-A1 THRU WS-A2", "RENAMES WS-CELL", "COBOL1655@69")]
    [InlineData("RENAMES WS-A1 THRU WS-A2", "RENAMES WS-A2 THRU WS-A1", "COBOL2740@69")]
    public void ARefusedRedefinesOrRenames_IsReportedOnce(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>The file control entry (§2023:12.4.5).</summary>
    [Theory]
    [InlineData("ORGANIZATION IS SEQUENTIAL\n", "ORGANIZATION IS SEQUENTIAL ACCESS MODE IS DYNAMIC\n", "COBOL1858@7")]
    [InlineData("RELATIVE KEY IS WS-RK", "RELATIVE KEY IS WS-RL", "COBOL1639@12")]
    [InlineData("RELATIVE KEY IS WS-RK", "RELATIVE KEY IS WS-STATUS", "COBOL0863@12")]
    [InlineData("RELATIVE KEY IS WS-RK", "RELATIVE KEY IS REL-ID", "COBOL0863@12")]
    [InlineData("        RELATIVE KEY IS WS-RK\n", "", "COBOL0863@9")]
    [InlineData("RECORD KEY IS IDX-KEY", "RECORD KEY IS IDX-KEZ", "COBOL0863@17")]
    [InlineData("RECORD KEY IS IDX-KEY", "RECORD KEY IS WS-RK", "COBOL0863@17")]
    [InlineData("        RECORD KEY IS IDX-KEY\n", "", "COBOL5701@14")]
    [InlineData("WS-STATUS.\n    SELECT REL", "WS-STATUZ.\n    SELECT REL", "COBOL1639@8")]
    [InlineData("WS-STATUS.\n    SELECT REL", "WS-N.\n    SELECT REL", "COBOL2455@8")]
    [InlineData("    SELECT SEQ-F ASSIGN TO \"seq.dat\"\n        ORGANIZATION IS SEQUENTIAL\n        FILE STATUS IS WS-STATUS.\n", "", "COBOL2636@20")]
    [InlineData("    SELECT IDX-F ASSIGN TO \"idx.dat\"\n        ORGANIZATION IS INDEXED\n        ACCESS MODE IS DYNAMIC\n        RECORD KEY IS IDX-KEY\n        FILE STATUS IS WS-STATUS.\n", "", "COBOL2636@29")]
    [InlineData("    SELECT SRT-F ASSIGN TO \"srt.dat\".\n", "", "COBOL2636@37")]
    [InlineData("    SELECT PRT-F ASSIGN TO \"prt.dat\".\n", "", "COBOL2636@41")]
    [InlineData("SELECT IDX-F", "SELECT IDY-F", "COBOL2636@34")]
    [InlineData("ORGANIZATION IS INDEXED\n", "ORGANIZATION IS INDEXED ORGANIZATION IS INDEXED\n", "COBOL2423@15")]
    [InlineData("ORGANIZATION IS RELATIVE", "ORGANIZATION IS SEQUENTIAL", "COBOL1858@11")]
    [InlineData("ORGANIZATION IS INDEXED", "ORGANIZATION IS RELATIVE", "COBOL0863@17")]
    public void ARefusedFileControlEntry_IsReportedOnce(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>The file description entry: what the record area or the linage page would decide is not asked.</summary>
    [Theory]
    [InlineData("FD  REL-F.\n", "", "COBOL2635@9")]
    [InlineData("FD  IDX-F.", "FD  IDY-F.", "COBOL2636@34")]
    [InlineData("SD  SRT-F.", "FD  SRT-F.", "COBOL1757@91")]
    [InlineData("BLOCK CONTAINS 10", "BLOCK CONTAINS 0 TO 10", "COBOL2386@24")]
    [InlineData("RECORD CONTAINS 30", "RECORD CONTAINS 0", "COBOL2386@25")]
    [InlineData("RECORD CONTAINS 30", "RECORD CONTAINS 20", "COBOL2010@25")]
    [InlineData("RECORD CONTAINS 30", "RECORD CONTAINS 40 TO 30", "COBOL2009@25")]
    [InlineData("LINAGE IS 60", "LINAGE IS 0", "COBOL2386@43")]
    [InlineData("LINAGE IS 60", "LINAGE IS NOPE", "COBOL1639@43")]
    [InlineData("FOOTING AT 55", "FOOTING AT 75", "COBOL2025@43")]
    [InlineData("BLOCK CONTAINS 10 RECORDS", "BLOCK CONTAINS 10 RECORDS BLOCK CONTAINS 10 RECORDS", "COBOL2423@24")]
    [InlineData("FD  REL-F.", "FD  REL-F LINAGE IS 10.", "COBOL2604@30")]
    public void ARefusedFileDescriptionEntry_IsReportedOnce(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>A clause at a level that does not admit it, and a type or an item that is not defined.</summary>
    [Theory]
    [InlineData("01  SEQ-REC.\n", "", "COBOL2771@26")]
    [InlineData("JUSTIFIED RIGHT.", "JUSTIFIED RIGHT JUSTIFIED RIGHT.", "COBOL2423@67")]
    [InlineData("05  WS-A4          PIC X(10)", "05  WS-A4 EXTERNAL PIC X(10)", "COBOL2404@67")]
    [InlineData("WS-DATE-R REDEFINES WS-DATE.", "WS-DATE-R REDEFINES WS-DATE EXTERNAL.", "COBOL2404@58")]
    [InlineData("05  WS-A4          PIC X(10)", "05  WS-A4 GLOBAL PIC X(10)", "COBOL2404@67")]
    [InlineData("WS-NOTE PIC X(8)", "WS-NOTE TYPE NOPE", "COBOL5999@56", "COBOL0900@56")]
    [InlineData("01  WS-AREA.", "01  WS-AREB TYPE NOPE.\n01  WS-AREA.", "COBOL5999@62", "COBOL0900@62")]
    [InlineData("WS-NOTE PIC X(8)", "WS-NOTE SAME AS NOPE", "COBOL1556@56", "COBOL0900@56")]
    [InlineData("05  WS-A4          PIC X(10)", "05  WS-A4 BASED PIC X(10)", "COBOL2404@67", "COBOL0900@67")]
    [InlineData("USING LK-REC.", "USING LK-RECC.", "COBOL0888@76")]
    [InlineData("USING LK-REC.", "USING WS-DATE.", "COBOL0888@76")]
    [InlineData("USING LK-REC.", "USING LK-A.", "COBOL0888@76")]
    [InlineData("LINKAGE SECTION.\n", "", "COBOL0888@75")]
    public void ARefusedClauseOfAnEntry_IsReportedOnce(string written, string instead, string expected, string? at1985 = null) =>
        OneMessage(written, instead, expected, at1985);

    /// <summary>A right parenthesis that closes no left parenthesis (§2023:8.3.5 SR4). The text around it is read without it.</summary>
    [Theory]
    [InlineData("MOVE WS-N TO WS-KEY (RX)", "MOVE WS-N TO WS-KEY (RX))", "COBOL2995@95")]
    [InlineData("WS-MM * WS-DD\n", "WS-MM * WS-DD)\n", "COBOL2995@108")]
    [InlineData("IF A1-YES MOVE", "IF A1-YES) MOVE", "COBOL2995@109")]
    [InlineData("WS-NOTE (RX) (1:2) TO", "WS-NOTE (RX) (1:2)) TO", "COBOL2995@101")]
    [InlineData("WHEN WS-KEY (RX) = 3 DISPLAY", "WHEN WS-KEY (RX) = 3) DISPLAY", "COBOL2995@105")]
    [InlineData("UNTIL CX > 4\n", "UNTIL CX > 4)\n", "COBOL2995@96")]
    public void ASurplusRightParenthesis_IsReportedWhereItStands(string written, string instead, string expected) =>
        OneMessage(written, instead, expected, null);

    /// <summary>A word that names no division before DIVISION. Everything under the header is right, and the header before it too.</summary>
    [Theory]
    [InlineData("DATA DIVISION.", "DTA DIVISION.", "COBOL5506@21")]
    [InlineData("DATA DIVISION.", "FOO DIVISION.", "COBOL5506@21")]
    [InlineData("ENVIRONMENT DIVISION.", "ENVIROMENT DIVISION.", "COBOL5506@3")]
    [InlineData("IDENTIFICATION DIVISION.", "IDENTIFCATION DIVISION.", "COBOL5506@1")]
    [InlineData("PROCEDURE DIVISION", "PROCEDRE DIVISION", "COBOL5506@76")]
    [InlineData("PROCEDURE DIVISION", "MAIN DIVISION", "COBOL5506@76")]
    [InlineData("DATA DIVISION.", "DATA DVISION.", "COBOL5506@21")]
    public void AMisspeltDivisionHeader_IsReportedOnce(string written, string instead, string expected) =>
        OneMessage(written, instead, expected, null);

    /// <summary>An inline PERFORM without END-PERFORM, which its general format requires (§2023:14.9.28.2), is reported at the PERFORM.</summary>
    [Theory]
    [InlineData("            ADD WS-CELL (RX, CX) TO WS-N\n        END-PERFORM\n", "            ADD WS-CELL (RX, CX) TO WS-N\n", "COBOL2996@93")]
    [InlineData("TO WS-A1\n    END-PERFORM\n", "TO WS-A1\n", "COBOL2996@93")]
    public void AnInlinePerformWithoutItsTerminator_IsReportedAtThePerform(string written, string instead, string expected) =>
        OneMessage(written, instead, expected, null);

    /// <summary>The scope terminator of these statements stands in brackets in their formats, so a period ends them as well.</summary>
    [Theory]
    [InlineData("    END-SEARCH\n", "")]
    [InlineData("    END-WRITE\n", "")]
    [InlineData("DISPLAY REL-TXT END-READ", "DISPLAY REL-TXT")]
    public void AStatementWhoseTerminatorIsOptional_IsAcceptedWithoutIt(string written, string instead) =>
        OneMessage(written, instead, "", null);
}
