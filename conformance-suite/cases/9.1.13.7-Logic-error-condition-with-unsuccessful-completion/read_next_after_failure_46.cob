*>--- conformance-case
*> id: read_next_after_failure_46
*> rules: [GR-9.1.13.7-6, GR-14.9.30.4-18, GR-14.9.30.4-21, GR-14.9.41.4-7, 2014-GR-9.1.12.6-6, 2014-GR-14.9.29.3-16,
*>    2014-GR-14.9.29.3-19, 2014-GR-14.9.37.3-7, 2002-GR-9.1.12.6-6, 2002-GR-14.8.29.3-15, 2002-GR-14.8.29.3-18,
*>    2002-GR-14.8.37.3-7, 2014-GR-14.9.29.3-17, GR-14.9.30.4-13]
*> accept: {from: 2002}
*> requires: [A.3-32, A.4.12]
*> source-format: free
*>---
*> §2014:9.1.12.6 GR6: "I-O status = 46. A sequential READ statement is attempted referencing a file connector open in the
*> input or I-O mode and no valid next record has been established because" a) the preceding START was unsuccessful or b) the
*> preceding READ was. §2014:14.9.29.3 GR16: after an unsuccessful READ "the file position indicator is set to indicate that
*> no valid record position has been established."
*> The file holds records 2 and 4. The READ NEXT follows: a random READ of record 1 (23); a READ NEXT that was itself 46; a
*> START that finds no record (23); a READ NEXT that met the end of the file (10). Every one is 46, though the file holds
*> records. A random READ that succeeds makes READ NEXT possible again (record 4 follows record 2).
*> Then the file is open in the I-O mode, and a READ NEXT is 46 after the random READ of record 1 and after the START.
*> 46 is neither an at end condition nor a success, so neither phrase of the READ is executed. The action after a fatal
*> status is the implementor's (§2014:9.1.12), so the USE procedure leaves by RESUME.
IDENTIFICATION DIVISION.
PROGRAM-ID. READ46.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "read46.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 RK PIC 9(2).
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D1-P.
    DISPLAY "USE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    OPEN OUTPUT F
    MOVE 2 TO RK
    MOVE "R002" TO R
    WRITE R
    MOVE 4 TO RK
    MOVE "R004" TO R
    WRITE R
    CLOSE F
    OPEN INPUT F
    MOVE 1 TO RK
    PERFORM RANDOM-READ
    PERFORM NEXT-READ
    PERFORM NEXT-READ
    MOVE 2 TO RK
    PERFORM RANDOM-READ
    PERFORM NEXT-READ
    PERFORM START-NO-RECORD
    PERFORM NEXT-READ
    MOVE 4 TO RK
    PERFORM RANDOM-READ
    PERFORM NEXT-READ
    PERFORM NEXT-READ
    CLOSE F
    OPEN I-O F
    MOVE 1 TO RK
    PERFORM RANDOM-READ
    PERFORM NEXT-READ
    PERFORM START-NO-RECORD
    PERFORM NEXT-READ
    CLOSE F
    STOP RUN.
START-NO-RECORD.
    MOVE 7 TO RK
    START F KEY IS EQUAL TO RK
        INVALID KEY DISPLAY "START " FS
        NOT INVALID KEY DISPLAY "START FOUND " FS
    END-START.
RANDOM-READ.
    READ F
        INVALID KEY DISPLAY "READ " FS
        NOT INVALID KEY DISPLAY "READ " FS " " R
    END-READ.
NEXT-READ.
    DISPLAY "READ NEXT"
    READ F NEXT RECORD
        AT END DISPLAY "AT END " FS
        NOT AT END DISPLAY "NEXT " FS " " R
    END-READ.
